package com.doan.backend.modules.friendship.service.impl;

import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.friendship.dto.request.SendFriendRequest;
import com.doan.backend.modules.friendship.dto.response.FriendshipResponse;
import com.doan.backend.modules.friendship.entity.FriendshipEntity;
import com.doan.backend.modules.friendship.entity.FriendshipStatus;
import com.doan.backend.modules.friendship.event.FriendshipEventPublisher;
import com.doan.backend.modules.friendship.mapper.FriendshipMapper;
import com.doan.backend.modules.friendship.repository.FriendshipRepository;
import com.doan.backend.modules.friendship.service.FriendshipService;
import com.doan.backend.modules.user.service.UserService;
import com.doan.backend.security.FirebaseUserPrincipal;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class FriendshipServiceImpl implements FriendshipService {

    private final FriendshipRepository friendshipRepository;
    private final FriendshipMapper friendshipMapper;
    private final UserService userService;
    private final FriendshipEventPublisher eventPublisher;

    @Override
    @Transactional
    public FriendshipResponse sendRequest(SendFriendRequest request, FirebaseUserPrincipal principal) {
        String sender = principal.getUid();
        String receiver = request.getReceiverId();

        if (sender.equals(receiver)) {
            throw new AppException(ErrorCode.CANNOT_FRIEND_SELF);
        }

        if (userService.findSummaryByUid(receiver) == null) {
            throw new AppException(ErrorCode.USER_NOT_FOUND);
        }

        var existing = friendshipRepository.findBetween(sender, receiver);
        if (existing.isPresent()) {
            FriendshipEntity friendship = existing.get();
            if (!FriendshipStatus.REJECTED.equals(friendship.getStatus())) {
                throw new AppException(ErrorCode.FRIENDSHIP_ALREADY_EXISTS);
            }
            return resendRejectedRequest(friendship, sender, receiver, principal.getUid());
        }

        FriendshipEntity entity = FriendshipEntity.builder()
                .id(UUID.randomUUID())
                .senderId(sender)
                .receiverId(receiver)
                .status(FriendshipStatus.PENDING)
                .build();

        try {
            FriendshipEntity saved = friendshipRepository.saveAndFlush(entity);
            eventPublisher.publishRequestReceived(saved);
            log.info("Friendship {} requested: {} -> {}", saved.getId(), sender, receiver);
            Map<String, com.doan.backend.modules.user.dto.response.UserSummaryResponse> summaries =
                    userService.getUserSummaries(List.of(receiver));
            return buildResponse(saved, principal.getUid(), summaries);
        } catch (DataIntegrityViolationException ex) {
            throw new AppException(ErrorCode.FRIENDSHIP_ALREADY_EXISTS);
        }
    }

    @Override
    @Transactional(readOnly = true)
    public List<FriendshipResponse> list(String status, FirebaseUserPrincipal principal) {
        String uid = principal.getUid();
        List<FriendshipEntity> entities = StringUtils.hasText(status)
                ? friendshipRepository.findByUserIdAndStatus(uid, status.trim().toLowerCase())
                : friendshipRepository.findByUserId(uid);
        List<String> otherUids = entities.stream()
                .map(e -> e.getSenderId().equals(uid) ? e.getReceiverId() : e.getSenderId())
                .distinct()
                .toList();
        Map<String, com.doan.backend.modules.user.dto.response.UserSummaryResponse> summaries =
                userService.getUserSummaries(otherUids);
        return entities.stream().map(e -> buildResponse(e, uid, summaries)).toList();
    }

    @Override
    @Transactional(readOnly = true)
    public List<FriendshipResponse> listPendingReceived(FirebaseUserPrincipal principal) {
        List<FriendshipEntity> entities = friendshipRepository.findPendingReceived(principal.getUid());
        List<String> otherUids = entities.stream()
                .map(FriendshipEntity::getSenderId)
                .distinct()
                .toList();
        Map<String, com.doan.backend.modules.user.dto.response.UserSummaryResponse> summaries =
                userService.getUserSummaries(otherUids);
        return entities.stream().map(e -> buildResponse(e, principal.getUid(), summaries)).toList();
    }

    @Override
    @Transactional(readOnly = true)
    public List<FriendshipResponse> listPendingSent(FirebaseUserPrincipal principal) {
        List<FriendshipEntity> entities = friendshipRepository.findPendingSent(principal.getUid());
        List<String> otherUids = entities.stream()
                .map(FriendshipEntity::getReceiverId)
                .distinct()
                .toList();
        Map<String, com.doan.backend.modules.user.dto.response.UserSummaryResponse> summaries =
                userService.getUserSummaries(otherUids);
        return entities.stream().map(e -> buildResponse(e, principal.getUid(), summaries)).toList();
    }

    @Override
    @Transactional
    public FriendshipResponse accept(UUID id, FirebaseUserPrincipal principal) {
        FriendshipEntity f = requireFriendship(id);
        if (!f.getReceiverId().equals(principal.getUid())) {
            throw new AppException(ErrorCode.NOT_FRIENDSHIP_RECEIVER);
        }
        if (!FriendshipStatus.PENDING.equals(f.getStatus())) {
            throw new AppException(ErrorCode.FRIENDSHIP_NOT_PENDING);
        }
        f.setStatus(FriendshipStatus.ACCEPTED);
        f.setAcceptedAt(Instant.now());
        Map<String, com.doan.backend.modules.user.dto.response.UserSummaryResponse> summaries =
                userService.getUserSummaries(List.of(f.getSenderId(), f.getReceiverId()));
        return buildResponse(friendshipRepository.save(f), principal.getUid(), summaries);
    }

    @Override
    @Transactional
    public FriendshipResponse reject(UUID id, FirebaseUserPrincipal principal) {
        FriendshipEntity f = requireFriendship(id);
        if (!f.getReceiverId().equals(principal.getUid())) {
            throw new AppException(ErrorCode.NOT_FRIENDSHIP_RECEIVER);
        }
        if (!FriendshipStatus.PENDING.equals(f.getStatus())) {
            throw new AppException(ErrorCode.FRIENDSHIP_NOT_PENDING);
        }
        f.setStatus(FriendshipStatus.REJECTED);
        Map<String, com.doan.backend.modules.user.dto.response.UserSummaryResponse> summaries =
                userService.getUserSummaries(List.of(f.getSenderId(), f.getReceiverId()));
        return buildResponse(friendshipRepository.save(f), principal.getUid(), summaries);
    }

    @Override
    @Transactional
    public void unfriend(UUID id, FirebaseUserPrincipal principal) {
        FriendshipEntity f = requireFriendship(id);
        if (!f.getSenderId().equals(principal.getUid()) && !f.getReceiverId().equals(principal.getUid())) {
            throw new AppException(ErrorCode.NOT_FRIENDSHIP_PARTICIPANT);
        }
        friendshipRepository.delete(f);
        log.info("Friendship {} removed by {}", id, principal.getUid());
    }

    // ----- helpers -----

    private FriendshipEntity requireFriendship(UUID id) {
        return friendshipRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.FRIENDSHIP_NOT_FOUND));
    }

    private FriendshipResponse resendRejectedRequest(FriendshipEntity friendship, String sender,
                                                     String receiver, String callerUid) {
        friendship.setSenderId(sender);
        friendship.setReceiverId(receiver);
        friendship.setStatus(FriendshipStatus.PENDING);
        friendship.setAcceptedAt(null);
        friendship.setCreatedAt(Instant.now());
        FriendshipEntity saved = friendshipRepository.saveAndFlush(friendship);
        eventPublisher.publishRequestReceived(saved);
        log.info("Friendship {} requested again: {} -> {}", saved.getId(), sender, receiver);
        Map<String, com.doan.backend.modules.user.dto.response.UserSummaryResponse> summaries =
                userService.getUserSummaries(List.of(receiver));
        return buildResponse(saved, callerUid, summaries);
    }

    private FriendshipResponse buildResponse(FriendshipEntity entity, String callerUid,
                                           Map<String, com.doan.backend.modules.user.dto.response.UserSummaryResponse> summaries) {
        FriendshipResponse resp = friendshipMapper.toResponse(entity);
        String otherUid = entity.getSenderId().equals(callerUid)
                ? entity.getReceiverId()
                : entity.getSenderId();
        resp.setOtherUser(summaries.get(otherUid));
        return resp;
    }
}
