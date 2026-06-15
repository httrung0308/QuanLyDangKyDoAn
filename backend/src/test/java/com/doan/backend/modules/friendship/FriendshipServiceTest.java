package com.doan.backend.modules.friendship;

import com.doan.backend.modules.friendship.dto.request.SendFriendRequest;
import com.doan.backend.modules.friendship.dto.response.FriendshipResponse;
import com.doan.backend.modules.friendship.entity.FriendshipEntity;
import com.doan.backend.modules.friendship.entity.FriendshipStatus;
import com.doan.backend.modules.friendship.event.FriendshipEventPublisher;
import com.doan.backend.modules.friendship.mapper.FriendshipMapper;
import com.doan.backend.modules.friendship.repository.FriendshipRepository;
import com.doan.backend.modules.friendship.service.impl.FriendshipServiceImpl;
import com.doan.backend.modules.user.service.UserService;
import com.doan.backend.modules.user.dto.response.UserSummaryResponse;
import com.doan.backend.security.FirebaseUserPrincipal;
import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import org.springframework.dao.DataIntegrityViolationException;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class FriendshipServiceTest {

    @Mock
    private FriendshipRepository friendshipRepository;
    @Mock
    private UserService userService;
    @Mock
    private FriendshipMapper friendshipMapper;
    @Mock
    private FriendshipEventPublisher eventPublisher;

    @InjectMocks
    private FriendshipServiceImpl friendshipService;

    private String userA;
    private String userB;
    private String userC;
    private UUID friendshipId;

    @BeforeEach
    void setUp() {
        userA = "user-a";
        userB = "user-b";
        userC = "user-c";
        friendshipId = UUID.randomUUID();
    }

    @Test
    void sendRequest_success() {
        SendFriendRequest request = new SendFriendRequest();
        request.setReceiverId(userB);
        FirebaseUserPrincipal principalA = new FirebaseUserPrincipal(userA, "a@test.com", Role.STUDENT);

        when(userService.findSummaryByUid(userB)).thenReturn(
                UserSummaryResponse.builder().id(userB).displayName("User B").build());
        when(userService.getUserSummaries(anyList())).thenReturn(java.util.Collections.emptyMap());
        when(friendshipRepository.findBetween(userA, userB)).thenReturn(Optional.empty());
        when(friendshipRepository.saveAndFlush(any(FriendshipEntity.class))).thenAnswer(inv -> {
            FriendshipEntity e = inv.getArgument(0);
            e.setId(friendshipId);
            return e;
        });
        when(friendshipMapper.toResponse(any(FriendshipEntity.class))).thenReturn(
                FriendshipResponse.builder().id(friendshipId).build());

        FriendshipResponse response = friendshipService.sendRequest(request, principalA);

        assertThat(response).isNotNull();
        verify(friendshipRepository).saveAndFlush(any(FriendshipEntity.class));
        verify(eventPublisher).publishRequestReceived(any(FriendshipEntity.class));
    }

    @Test
    void sendRequest_toSelf_throws() {
        SendFriendRequest request = new SendFriendRequest();
        request.setReceiverId(userA);
        FirebaseUserPrincipal principalA = new FirebaseUserPrincipal(userA, "a@test.com", Role.STUDENT);

        assertThatThrownBy(() -> friendshipService.sendRequest(request, principalA))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.CANNOT_FRIEND_SELF));
    }

    @Test
    void sendRequest_alreadyExists_throws() {
        SendFriendRequest request = new SendFriendRequest();
        request.setReceiverId(userB);
        FirebaseUserPrincipal principalA = new FirebaseUserPrincipal(userA, "a@test.com", Role.STUDENT);

        when(userService.findSummaryByUid(userB)).thenReturn(
                UserSummaryResponse.builder().id(userB).displayName("User B").build());
        when(friendshipRepository.findBetween(userA, userB)).thenReturn(Optional.of(
                FriendshipEntity.builder().id(friendshipId).build()));

        assertThatThrownBy(() -> friendshipService.sendRequest(request, principalA))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.FRIENDSHIP_ALREADY_EXISTS));
    }

    @Test
    void sendRequest_afterRejected_resendsExistingFriendship() {
        SendFriendRequest request = new SendFriendRequest();
        request.setReceiverId(userB);
        FirebaseUserPrincipal principalA = new FirebaseUserPrincipal(userA, "a@test.com", Role.STUDENT);
        FriendshipEntity rejected = FriendshipEntity.builder()
                .id(friendshipId)
                .senderId(userA)
                .receiverId(userB)
                .status(FriendshipStatus.REJECTED)
                .createdAt(Instant.now().minusSeconds(60))
                .build();

        when(userService.findSummaryByUid(userB)).thenReturn(
                UserSummaryResponse.builder().id(userB).displayName("User B").build());
        when(userService.getUserSummaries(List.of(userB))).thenReturn(java.util.Collections.emptyMap());
        when(friendshipRepository.findBetween(userA, userB)).thenReturn(Optional.of(rejected));
        when(friendshipRepository.saveAndFlush(rejected)).thenReturn(rejected);
        when(friendshipMapper.toResponse(rejected)).thenReturn(
                FriendshipResponse.builder()
                        .id(friendshipId)
                        .senderId(userA)
                        .receiverId(userB)
                        .status(FriendshipStatus.PENDING)
                        .build());

        FriendshipResponse response = friendshipService.sendRequest(request, principalA);

        assertThat(response).isNotNull();
        assertThat(rejected.getStatus()).isEqualTo(FriendshipStatus.PENDING);
        assertThat(rejected.getSenderId()).isEqualTo(userA);
        assertThat(rejected.getReceiverId()).isEqualTo(userB);
        assertThat(rejected.getAcceptedAt()).isNull();
        verify(friendshipRepository).saveAndFlush(rejected);
        verify(eventPublisher).publishRequestReceived(rejected);
    }

    @Test
    void sendRequest_reciprocalRaceUniqueViolation_throwsAlreadyExists() {
        SendFriendRequest request = new SendFriendRequest();
        request.setReceiverId(userB);
        FirebaseUserPrincipal principalA = new FirebaseUserPrincipal(userA, "a@test.com", Role.STUDENT);

        when(userService.findSummaryByUid(userB)).thenReturn(
                UserSummaryResponse.builder().id(userB).displayName("User B").build());
        when(friendshipRepository.findBetween(userA, userB)).thenReturn(Optional.empty());
        when(friendshipRepository.saveAndFlush(any(FriendshipEntity.class)))
                .thenThrow(new DataIntegrityViolationException("duplicate unordered pair"));

        assertThatThrownBy(() -> friendshipService.sendRequest(request, principalA))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.FRIENDSHIP_ALREADY_EXISTS));
    }

    @Test
    void accept_asReceiver_success() {
        FirebaseUserPrincipal principalB = new FirebaseUserPrincipal(userB, "b@test.com", Role.STUDENT);

        FriendshipEntity entity = FriendshipEntity.builder()
                .id(friendshipId)
                .senderId(userA)
                .receiverId(userB)
                .status(FriendshipStatus.PENDING)
                .createdAt(Instant.now())
                .build();

        when(friendshipRepository.findById(friendshipId)).thenReturn(Optional.of(entity));
        when(friendshipRepository.save(any(FriendshipEntity.class))).thenReturn(entity);
        when(friendshipMapper.toResponse(any(FriendshipEntity.class))).thenReturn(
                FriendshipResponse.builder().id(friendshipId).status(FriendshipStatus.ACCEPTED).build());

        FriendshipResponse response = friendshipService.accept(friendshipId, principalB);

        assertThat(response).isNotNull();
        verify(friendshipRepository).save(entity);
    }

    @Test
    void accept_asNonReceiver_throws() {
        FirebaseUserPrincipal principalA = new FirebaseUserPrincipal(userA, "a@test.com", Role.STUDENT);

        FriendshipEntity entity = FriendshipEntity.builder()
                .id(friendshipId)
                .senderId(userA)
                .receiverId(userB)
                .status(FriendshipStatus.PENDING)
                .createdAt(Instant.now())
                .build();

        when(friendshipRepository.findById(friendshipId)).thenReturn(Optional.of(entity));

        assertThatThrownBy(() -> friendshipService.accept(friendshipId, principalA))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.NOT_FRIENDSHIP_RECEIVER));
    }

    @Test
    void list_returnsAcceptedFriends() {
        FirebaseUserPrincipal principalA = new FirebaseUserPrincipal(userA, "a@test.com", Role.STUDENT);

        FriendshipEntity entity = FriendshipEntity.builder()
                .id(friendshipId)
                .senderId(userA)
                .receiverId(userB)
                .status(FriendshipStatus.ACCEPTED)
                .createdAt(Instant.now())
                .acceptedAt(Instant.now())
                .build();

        when(friendshipRepository.findByUserIdAndStatus(userA, "accepted"))
                .thenReturn(List.of(entity));
        when(friendshipMapper.toResponse(any(FriendshipEntity.class))).thenReturn(
                FriendshipResponse.builder().id(friendshipId).build());

        List<FriendshipResponse> result = friendshipService.list("accepted", principalA);

        assertThat(result).hasSize(1);
    }

    @Test
    void listPendingSent_returnsOutgoingRequests() {
        FirebaseUserPrincipal principalA = new FirebaseUserPrincipal(userA, "a@test.com", Role.STUDENT);

        FriendshipEntity entity = FriendshipEntity.builder()
                .id(friendshipId)
                .senderId(userA)
                .receiverId(userB)
                .status(FriendshipStatus.PENDING)
                .createdAt(Instant.now())
                .build();

        when(friendshipRepository.findPendingSent(userA)).thenReturn(List.of(entity));
        when(userService.getUserSummaries(List.of(userB))).thenReturn(java.util.Collections.emptyMap());
        when(friendshipMapper.toResponse(any(FriendshipEntity.class))).thenReturn(
                FriendshipResponse.builder().id(friendshipId).status(FriendshipStatus.PENDING).build());

        List<FriendshipResponse> result = friendshipService.listPendingSent(principalA);

        assertThat(result).hasSize(1);
        verify(friendshipRepository).findPendingSent(userA);
    }

    @Test
    void unfriend_asNonParticipant_throws() {
        FirebaseUserPrincipal principalC = new FirebaseUserPrincipal(userC, "c@test.com", Role.STUDENT);

        FriendshipEntity entity = FriendshipEntity.builder()
                .id(friendshipId)
                .senderId(userA)
                .receiverId(userB)
                .status(FriendshipStatus.ACCEPTED)
                .createdAt(Instant.now())
                .build();

        when(friendshipRepository.findById(friendshipId)).thenReturn(Optional.of(entity));

        assertThatThrownBy(() -> friendshipService.unfriend(friendshipId, principalC))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.NOT_FRIENDSHIP_PARTICIPANT));
    }
}
