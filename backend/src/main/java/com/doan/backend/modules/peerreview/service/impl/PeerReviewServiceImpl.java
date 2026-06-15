package com.doan.backend.modules.peerreview.service.impl;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.course.service.CourseService;
import com.doan.backend.modules.group.entity.GroupEntity;
import com.doan.backend.modules.group.entity.GroupMemberEntity;
import com.doan.backend.modules.group.entity.GroupStatus;
import com.doan.backend.modules.group.repository.GroupMemberRepository;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.modules.peerreview.dto.request.BatchPeerReviewRequest;
import com.doan.backend.modules.peerreview.dto.request.CreatePeerReviewRequest;
import com.doan.backend.modules.peerreview.dto.response.PeerReviewResponse;
import com.doan.backend.modules.peerreview.entity.PeerReviewEntity;
import com.doan.backend.modules.peerreview.mapper.PeerReviewMapper;
import com.doan.backend.modules.peerreview.repository.PeerReviewRepository;
import com.doan.backend.modules.peerreview.service.PeerReviewService;
import com.doan.backend.security.FirebaseUserPrincipal;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

@Slf4j
@Service
@RequiredArgsConstructor
public class PeerReviewServiceImpl implements PeerReviewService {

    private final PeerReviewRepository peerReviewRepository;
    private final PeerReviewMapper peerReviewMapper;
    private final GroupRepository groupRepository;
    private final GroupMemberRepository groupMemberRepository;
    private final CourseService courseService;

    @Override
    @Transactional
    public PeerReviewResponse submit(CreatePeerReviewRequest request, FirebaseUserPrincipal principal) {
        if (principal.getUid().equals(request.getRevieweeId())) {
            throw new AppException(ErrorCode.CANNOT_REVIEW_SELF);
        }

        GroupEntity group = groupRepository.findById(request.getGroupId())
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));

        if (!groupMemberRepository.existsByGroupIdAndUserId(group.getId(), principal.getUid())) {
            throw new AppException(ErrorCode.NOT_GROUP_MEMBER);
        }
        if (!groupMemberRepository.existsByGroupIdAndUserId(group.getId(), request.getRevieweeId())) {
            throw new AppException(ErrorCode.REVIEWEE_NOT_MEMBER);
        }

        if (!GroupStatus.REGISTERED.equals(group.getStatus())
                && !GroupStatus.COMPLETED.equals(group.getStatus())) {
            throw new AppException(ErrorCode.PEER_REVIEW_GROUP_NOT_READY);
        }

        if (peerReviewRepository.existsByGroupIdAndReviewerIdAndRevieweeId(
                group.getId(), principal.getUid(), request.getRevieweeId())) {
            throw new AppException(ErrorCode.PEER_REVIEW_ALREADY_EXISTS);
        }

        PeerReviewEntity entity = PeerReviewEntity.builder()
                .id(UUID.randomUUID())
                .groupId(group.getId())
                .courseId(group.getCourseId())
                .reviewerId(principal.getUid())
                .revieweeId(request.getRevieweeId())
                .contribution(request.getContribution())
                .cooperation(request.getCooperation())
                .punctuality(request.getPunctuality())
                .comment(request.getComment())
                .anonymous(Boolean.TRUE.equals(request.getAnonymous()))
                .build();

        try {
            PeerReviewEntity saved = peerReviewRepository.saveAndFlush(entity);
            log.info("Peer review {} submitted by {} for {} in group {}",
                    saved.getId(), principal.getUid(), request.getRevieweeId(), group.getId());
            return toResponse(saved, principal);
        } catch (DataIntegrityViolationException ex) {
            throw new AppException(ErrorCode.PEER_REVIEW_ALREADY_EXISTS);
        }
    }

    @Override
    @Transactional
    public List<PeerReviewResponse> submitBatch(BatchPeerReviewRequest request, FirebaseUserPrincipal principal) {
        validateBatchRequest(request, principal);
        return request.getReviews().stream()
                .map(review -> submit(review, principal))
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public List<PeerReviewResponse> listByGroup(UUID groupId, FirebaseUserPrincipal principal) {
        groupRepository.findById(groupId)
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));

        boolean privileged = isPrivileged(principal.getRole(), principal.getUid(), groupId);
        if (!privileged && !groupMemberRepository.existsByGroupIdAndUserId(groupId, principal.getUid())) {
            throw new AppException(ErrorCode.NOT_GROUP_MEMBER);
        }

        List<PeerReviewEntity> entities = privileged
                ? peerReviewRepository.findByGroupId(groupId)
                : peerReviewRepository.findByGroupIdAndRevieweeId(groupId, principal.getUid());

        return entities.stream()
                .map(e -> toResponse(e, principal))
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public List<PeerReviewResponse> listSubmitted(UUID groupId, FirebaseUserPrincipal principal) {
        groupRepository.findById(groupId)
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));
        if (!groupMemberRepository.existsByGroupIdAndUserId(groupId, principal.getUid())) {
            throw new AppException(ErrorCode.NOT_GROUP_MEMBER);
        }
        return peerReviewRepository.findByGroupIdAndReviewerId(groupId, principal.getUid()).stream()
                .map(e -> toResponse(e, principal))
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public Page<PeerReviewResponse> listReceived(FirebaseUserPrincipal principal, Pageable pageable) {
        return peerReviewRepository.findByRevieweeId(principal.getUid(), pageable)
                .map(e -> toResponse(e, principal));
    }

    @Override
    @Transactional(readOnly = true)
    public boolean hasSubmitted(UUID groupId, FirebaseUserPrincipal principal) {
        groupRepository.findById(groupId)
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));
        if (!groupMemberRepository.existsByGroupIdAndUserId(groupId, principal.getUid())) {
            throw new AppException(ErrorCode.NOT_GROUP_MEMBER);
        }
        Set<String> expectedReviewees = getExpectedReviewees(groupId, principal.getUid());
        Set<String> submittedReviewees = peerReviewRepository
                .findRevieweeIdsByGroupIdAndReviewerId(groupId, principal.getUid())
                .stream()
                .collect(Collectors.toSet());
        return !expectedReviewees.isEmpty() && submittedReviewees.containsAll(expectedReviewees);
    }

    // ----- helpers -----

    private void validateBatchRequest(BatchPeerReviewRequest request, FirebaseUserPrincipal principal) {
        List<CreatePeerReviewRequest> reviews = request.getReviews();
        UUID groupId = reviews.get(0).getGroupId();
        if (reviews.stream().anyMatch(review -> !groupId.equals(review.getGroupId()))) {
            throw new AppException(ErrorCode.VALIDATION_FAILED);
        }

        GroupEntity group = groupRepository.findById(groupId)
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));
        if (!groupMemberRepository.existsByGroupIdAndUserId(group.getId(), principal.getUid())) {
            throw new AppException(ErrorCode.NOT_GROUP_MEMBER);
        }
        if (!GroupStatus.REGISTERED.equals(group.getStatus())
                && !GroupStatus.COMPLETED.equals(group.getStatus())) {
            throw new AppException(ErrorCode.PEER_REVIEW_GROUP_NOT_READY);
        }

        Set<String> revieweeIds = reviews.stream()
                .map(CreatePeerReviewRequest::getRevieweeId)
                .collect(Collectors.toSet());
        if (revieweeIds.size() != reviews.size()) {
            throw new AppException(ErrorCode.VALIDATION_FAILED);
        }
        if (revieweeIds.contains(principal.getUid())) {
            throw new AppException(ErrorCode.CANNOT_REVIEW_SELF);
        }

        Set<String> expectedReviewees = groupMemberRepository.findByGroupId(group.getId()).stream()
                .map(GroupMemberEntity::getUserId)
                .filter(userId -> !principal.getUid().equals(userId))
                .collect(Collectors.toSet());
        if (!revieweeIds.equals(expectedReviewees)) {
            throw new AppException(ErrorCode.REVIEWEE_NOT_MEMBER);
        }

        Set<String> existingRevieweeIds = peerReviewRepository
                .findRevieweeIdsByGroupIdAndReviewerId(group.getId(), principal.getUid())
                .stream()
                .collect(Collectors.toSet());
        if (revieweeIds.stream().anyMatch(existingRevieweeIds::contains)) {
            throw new AppException(ErrorCode.PEER_REVIEW_ALREADY_EXISTS);
        }
    }

    private Set<String> getExpectedReviewees(UUID groupId, String reviewerId) {
        return groupMemberRepository.findByGroupId(groupId).stream()
                .map(GroupMemberEntity::getUserId)
                .filter(userId -> !reviewerId.equals(userId))
                .collect(Collectors.toSet());
    }

    private PeerReviewResponse toResponse(PeerReviewEntity entity, FirebaseUserPrincipal principal) {
        PeerReviewResponse resp = peerReviewMapper.toResponse(entity);
        boolean ownSubmission = principal.getUid().equals(entity.getReviewerId());
        if (Boolean.TRUE.equals(entity.getAnonymous())
                && !ownSubmission
                && !isPrivileged(principal.getRole(), principal.getUid(), entity.getGroupId())) {
            resp.setReviewerId(null);
        }
        return resp;
    }

    private boolean isPrivileged(Role role, String uid, UUID groupId) {
        if (role != Role.LECTURER && role != Role.ADMIN) {
            return false;
        }
        if (role == Role.ADMIN) {
            return true;
        }
        // Lecturer must teach the course of this group
        return groupRepository.findById(groupId)
                .map(g -> courseService.isLecturerOfCourse(g.getCourseId(), uid))
                .orElse(false);
    }
}
