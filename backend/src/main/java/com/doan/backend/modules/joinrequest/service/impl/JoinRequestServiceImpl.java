package com.doan.backend.modules.joinrequest.service.impl;

import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.common.enums.Role;
import com.doan.backend.modules.course.dto.response.CourseResponse;
import com.doan.backend.modules.course.service.CourseService;
import com.doan.backend.modules.group.entity.GroupEntity;
import com.doan.backend.modules.group.entity.GroupMemberEntity;
import com.doan.backend.modules.group.entity.GroupMemberRole;
import com.doan.backend.modules.group.repository.GroupMemberRepository;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.modules.joinrequest.dto.response.JoinRequestResponse;
import com.doan.backend.modules.joinrequest.entity.JoinRequestEntity;
import com.doan.backend.modules.joinrequest.entity.JoinRequestStatus;
import com.doan.backend.modules.joinrequest.event.JoinRequestEventPublisher;
import com.doan.backend.modules.joinrequest.mapper.JoinRequestMapper;
import com.doan.backend.modules.joinrequest.repository.JoinRequestRepository;
import com.doan.backend.modules.joinrequest.service.JoinRequestService;
import com.doan.backend.modules.user.dto.response.UserResponse;
import com.doan.backend.modules.user.service.UserService;
import com.doan.backend.security.FirebaseUserPrincipal;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class JoinRequestServiceImpl implements JoinRequestService {

    private final JoinRequestRepository joinRequestRepository;
    private final JoinRequestMapper joinRequestMapper;
    private final GroupRepository groupRepository;
    private final GroupMemberRepository groupMemberRepository;
    private final CourseService courseService;
    private final UserService userService;
    private final JoinRequestEventPublisher eventPublisher;

    @Override
    @Transactional
    public JoinRequestResponse request(UUID groupId, FirebaseUserPrincipal principal) {
        if (principal.getRole() != Role.STUDENT) {
            throw new AppException(ErrorCode.ACCESS_DENIED);
        }
        GroupEntity group = groupRepository.findById(groupId)
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));

        CourseResponse course = courseService.get(group.getCourseId());
        UserResponse user = userService.getByUid(principal.getUid());
        if (!courseService.mssvIsEnrolled(group.getCourseId(), user.getMssv())) {
            throw new AppException(ErrorCode.ACCESS_DENIED);
        }

        if (groupMemberRepository.existsByGroupIdAndUserId(groupId, principal.getUid())) {
            throw new AppException(ErrorCode.ALREADY_IN_GROUP_OF_COURSE,
                    "User is already a member of this group");
        }

        if (groupRepository.existsMembershipInCourse(principal.getUid(), group.getCourseId())) {
            throw new AppException(ErrorCode.ALREADY_IN_GROUP_OF_COURSE);
        }

        int currentSize = groupMemberRepository.countByGroupId(groupId);
        if (currentSize >= course.getMaxGroupSize()) {
            throw new AppException(ErrorCode.GROUP_FULL);
        }

        if (joinRequestRepository.existsByGroupIdAndUserIdAndStatus(groupId, principal.getUid(), JoinRequestStatus.PENDING)) {
            throw new AppException(ErrorCode.JOIN_REQUEST_ALREADY_PENDING);
        }

        JoinRequestEntity entity = JoinRequestEntity.builder()
                .id(UUID.randomUUID())
                .groupId(groupId)
                .userId(principal.getUid())
                .status(JoinRequestStatus.PENDING)
                .requestedAt(Instant.now())
                .build();

        JoinRequestEntity saved = joinRequestRepository.save(entity);
        return buildResponse(saved);
    }

    @Override
    @Transactional(readOnly = true)
    public List<JoinRequestResponse> getPendingRequests(UUID groupId, FirebaseUserPrincipal principal) {
        GroupEntity group = groupRepository.findById(groupId)
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));

        if (!group.getLeaderId().equals(principal.getUid())) {
            throw new AppException(ErrorCode.NOT_GROUP_LEADER);
        }

        return joinRequestRepository.findPendingByGroupId(groupId).stream()
                .map(this::buildResponse)
                .toList();
    }

    @Override
    @Transactional
    public JoinRequestResponse approve(UUID id, FirebaseUserPrincipal principal) {
        JoinRequestEntity request = joinRequestRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.JOIN_REQUEST_NOT_FOUND));

        if (!JoinRequestStatus.PENDING.equals(request.getStatus())) {
            throw new AppException(ErrorCode.JOIN_REQUEST_NOT_PENDING);
        }

        GroupEntity group = groupRepository.findByIdWithLock(request.getGroupId())
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));

        if (!group.getLeaderId().equals(principal.getUid())) {
            throw new AppException(ErrorCode.NOT_GROUP_LEADER);
        }

        CourseResponse course = courseService.get(group.getCourseId());
        int currentSize = groupMemberRepository.countByGroupId(group.getId());
        if (currentSize >= course.getMaxGroupSize()) {
            throw new AppException(ErrorCode.GROUP_FULL);
        }

        // Approve: add member + update request status
        GroupMemberEntity member = GroupMemberEntity.builder()
                .groupId(group.getId())
                .userId(request.getUserId())
                .courseId(group.getCourseId())
                .role(GroupMemberRole.MEMBER)
                .joinedAt(Instant.now())
                .build();
        groupMemberRepository.save(member);

        request.setStatus(JoinRequestStatus.APPROVED);
        request.setRespondedAt(Instant.now());
        JoinRequestEntity saved = joinRequestRepository.save(request);

        eventPublisher.publishApproved(saved, group.getLeaderId());

        log.info("Join request {} approved by leader {}", id, principal.getUid());
        return buildResponse(saved);
    }

    @Override
    @Transactional
    public JoinRequestResponse reject(UUID id, FirebaseUserPrincipal principal) {
        JoinRequestEntity request = joinRequestRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.JOIN_REQUEST_NOT_FOUND));

        if (!JoinRequestStatus.PENDING.equals(request.getStatus())) {
            throw new AppException(ErrorCode.JOIN_REQUEST_NOT_PENDING);
        }

        GroupEntity group = groupRepository.findById(request.getGroupId())
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));

        if (!group.getLeaderId().equals(principal.getUid())) {
            throw new AppException(ErrorCode.NOT_GROUP_LEADER);
        }

        request.setStatus(JoinRequestStatus.REJECTED);
        request.setRespondedAt(Instant.now());
        JoinRequestEntity saved = joinRequestRepository.save(request);

        eventPublisher.publishRejected(saved, group.getLeaderId());

        log.info("Join request {} rejected by leader {}", id, principal.getUid());
        return buildResponse(saved);
    }

    // ----- helpers -----

    private JoinRequestResponse buildResponse(JoinRequestEntity entity) {
        JoinRequestResponse resp = joinRequestMapper.toResponse(entity);
        UserResponse user = userService.getByUid(entity.getUserId());
        resp.setDisplayName(user.getDisplayName());
        return resp;
    }
}
