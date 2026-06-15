package com.doan.backend.modules.peerreview;

import com.doan.backend.modules.peerreview.dto.request.CreatePeerReviewRequest;
import com.doan.backend.modules.peerreview.dto.response.PeerReviewResponse;
import com.doan.backend.modules.peerreview.entity.PeerReviewEntity;
import com.doan.backend.modules.peerreview.mapper.PeerReviewMapper;
import com.doan.backend.modules.peerreview.repository.PeerReviewRepository;
import com.doan.backend.modules.peerreview.service.impl.PeerReviewServiceImpl;
import com.doan.backend.modules.group.repository.GroupMemberRepository;
import com.doan.backend.modules.group.entity.GroupEntity;
import com.doan.backend.modules.group.entity.GroupStatus;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.security.FirebaseUserPrincipal;
import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class PeerReviewServiceTest {

    @Mock
    private PeerReviewRepository peerReviewRepository;
    @Mock
    private GroupMemberRepository groupMemberRepository;
    @Mock
    private GroupRepository groupRepository;
    @Mock
    private PeerReviewMapper peerReviewMapper;

    @InjectMocks
    private PeerReviewServiceImpl peerReviewService;

    private String studentA;
    private String studentB;
    private String lecturerUid;
    private UUID groupId;
    private UUID courseId;
    private FirebaseUserPrincipal principalA;
    private FirebaseUserPrincipal principalB;
    private PeerReviewEntity peerReview;

    @BeforeEach
    void setUp() {
        studentA = "student-a";
        studentB = "student-b";
        lecturerUid = "lecturer-uid";
        groupId = UUID.randomUUID();
        courseId = UUID.randomUUID();

        principalA = new FirebaseUserPrincipal(studentA, "a@test.com", Role.STUDENT);
        principalB = new FirebaseUserPrincipal(studentB, "b@test.com", Role.STUDENT);

        peerReview = PeerReviewEntity.builder()
                .id(UUID.randomUUID())
                .groupId(groupId)
                .courseId(courseId)
                .reviewerId(studentA)
                .revieweeId(studentB)
                .contribution(Short.valueOf((short) 4))
                .cooperation(Short.valueOf((short) 5))
                .punctuality(Short.valueOf((short) 4))
                .comment("Great work!")
                .anonymous(true)
                .createdAt(Instant.now())
                .build();
    }

    @Test
    void submit_asStudent_success() {
        CreatePeerReviewRequest request = new CreatePeerReviewRequest();
        request.setGroupId(groupId);
        request.setRevieweeId(studentB);
        request.setContribution(Short.valueOf((short) 4));
        request.setCooperation(Short.valueOf((short) 5));
        request.setPunctuality(Short.valueOf((short) 4));
        request.setComment("Great teammate!");
        request.setAnonymous(true);

        GroupEntity group = GroupEntity.builder()
                .id(groupId)
                .courseId(courseId)
                .leaderId(studentA)
                .status(GroupStatus.REGISTERED)
                .build();

        when(groupRepository.findById(groupId)).thenReturn(java.util.Optional.of(group));
        when(groupMemberRepository.existsByGroupIdAndUserId(groupId, studentA)).thenReturn(true);
        when(groupMemberRepository.existsByGroupIdAndUserId(groupId, studentB)).thenReturn(true);
        when(peerReviewRepository.existsByGroupIdAndReviewerIdAndRevieweeId(groupId, studentA, studentB))
                .thenReturn(false);
        when(peerReviewRepository.saveAndFlush(any(PeerReviewEntity.class))).thenAnswer(inv -> {
            PeerReviewEntity e = inv.getArgument(0);
            e.setId(UUID.randomUUID());
            return e;
        });
        when(peerReviewMapper.toResponse(any(PeerReviewEntity.class))).thenReturn(
                PeerReviewResponse.builder().id(UUID.randomUUID()).revieweeId(studentB).build());

        PeerReviewResponse response = peerReviewService.submit(request, principalA);

        assertThat(response).isNotNull();
        verify(peerReviewRepository).saveAndFlush(any(PeerReviewEntity.class));
    }

    @Test
    void submit_cannotReviewSelf_throws() {
        CreatePeerReviewRequest request = new CreatePeerReviewRequest();
        request.setGroupId(groupId);
        request.setRevieweeId(studentA);
        request.setContribution(Short.valueOf((short) 4));
        request.setCooperation(Short.valueOf((short) 5));
        request.setPunctuality(Short.valueOf((short) 4));

        assertThatThrownBy(() -> peerReviewService.submit(request, principalA))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.CANNOT_REVIEW_SELF));
    }

    @Test
    void submit_duplicateReview_throws() {
        CreatePeerReviewRequest request = new CreatePeerReviewRequest();
        request.setGroupId(groupId);
        request.setRevieweeId(studentB);
        request.setContribution(Short.valueOf((short) 4));
        request.setCooperation(Short.valueOf((short) 5));
        request.setPunctuality(Short.valueOf((short) 4));

        GroupEntity group = GroupEntity.builder()
                .id(groupId)
                .courseId(courseId)
                .leaderId(studentA)
                .status(GroupStatus.REGISTERED)
                .build();

        when(groupRepository.findById(groupId)).thenReturn(java.util.Optional.of(group));
        when(groupMemberRepository.existsByGroupIdAndUserId(groupId, studentA)).thenReturn(true);
        when(groupMemberRepository.existsByGroupIdAndUserId(groupId, studentB)).thenReturn(true);
        when(peerReviewRepository.existsByGroupIdAndReviewerIdAndRevieweeId(groupId, studentA, studentB))
                .thenReturn(true);

        assertThatThrownBy(() -> peerReviewService.submit(request, principalA))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.PEER_REVIEW_ALREADY_EXISTS));
    }

    @Test
    void submit_revieweeNotMember_throws() {
        CreatePeerReviewRequest request = new CreatePeerReviewRequest();
        request.setGroupId(groupId);
        request.setRevieweeId(studentB);
        request.setContribution(Short.valueOf((short) 4));
        request.setCooperation(Short.valueOf((short) 5));
        request.setPunctuality(Short.valueOf((short) 4));

        GroupEntity group = GroupEntity.builder()
                .id(groupId)
                .courseId(courseId)
                .leaderId(studentA)
                .status(GroupStatus.REGISTERED)
                .build();

        when(groupRepository.findById(groupId)).thenReturn(java.util.Optional.of(group));
        when(groupMemberRepository.existsByGroupIdAndUserId(groupId, studentA)).thenReturn(true);
        when(groupMemberRepository.existsByGroupIdAndUserId(groupId, studentB)).thenReturn(false);

        assertThatThrownBy(() -> peerReviewService.submit(request, principalA))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.REVIEWEE_NOT_MEMBER));
    }

    @Test
    void listReceived_pagination_success() {
        Pageable pageable = PageRequest.of(0, 10);
        Page<PeerReviewEntity> page = new PageImpl<>(List.of(peerReview), pageable, 1);

        when(peerReviewRepository.findByRevieweeId(studentB, pageable)).thenReturn(page);
        when(peerReviewMapper.toResponse(any(PeerReviewEntity.class))).thenReturn(
                PeerReviewResponse.builder().id(peerReview.getId()).revieweeId(studentB).build());

        Page<PeerReviewResponse> result = peerReviewService.listReceived(principalB, pageable);

        assertThat(result.getContent()).hasSize(1);
    }

    @Test
    void listSubmitted_returnsReviewsCreatedByCurrentUser() {
        GroupEntity group = GroupEntity.builder()
                .id(groupId)
                .courseId(courseId)
                .leaderId(studentA)
                .status(GroupStatus.REGISTERED)
                .build();

        when(groupRepository.findById(groupId)).thenReturn(java.util.Optional.of(group));
        when(groupMemberRepository.existsByGroupIdAndUserId(groupId, studentA)).thenReturn(true);
        when(peerReviewRepository.findByGroupIdAndReviewerId(groupId, studentA))
                .thenReturn(List.of(peerReview));
        when(peerReviewMapper.toResponse(any(PeerReviewEntity.class))).thenReturn(
                PeerReviewResponse.builder()
                        .id(peerReview.getId())
                        .reviewerId(studentA)
                        .revieweeId(studentB)
                        .build());

        List<PeerReviewResponse> result = peerReviewService.listSubmitted(groupId, principalA);

        assertThat(result).hasSize(1);
        assertThat(result.get(0).getReviewerId()).isEqualTo(studentA);
        verify(peerReviewRepository).findByGroupIdAndReviewerId(groupId, studentA);
    }
}
