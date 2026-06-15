package com.doan.backend.modules.group.service.impl;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.course.dto.response.CourseResponse;
import com.doan.backend.modules.course.service.CourseService;
import com.doan.backend.modules.group.dto.request.CreateGroupRequest;
import com.doan.backend.modules.group.dto.request.JoinByCodeRequest;
import com.doan.backend.modules.group.dto.request.TransferLeaderRequest;
import com.doan.backend.modules.group.dto.request.UpdateGroupRequest;
import com.doan.backend.modules.group.dto.response.GroupMemberResponse;
import com.doan.backend.modules.group.dto.response.GroupResponse;
import com.doan.backend.modules.group.dto.response.GroupSummaryResponse;
import com.doan.backend.modules.group.entity.GroupEntity;
import com.doan.backend.modules.group.entity.GroupMemberEntity;
import com.doan.backend.modules.group.entity.GroupMemberRole;
import com.doan.backend.modules.group.entity.GroupMemberId;
import com.doan.backend.modules.group.entity.GroupStatus;
import com.doan.backend.modules.group.mapper.GroupMapper;
import com.doan.backend.modules.group.repository.GroupMemberRepository;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.modules.group.service.GroupService;
import com.doan.backend.modules.registration.service.RegistrationService;
import com.doan.backend.modules.user.dto.response.UserResponse;
import com.doan.backend.modules.user.dto.response.UserSummaryResponse;
import com.doan.backend.modules.user.service.UserService;
import com.doan.backend.security.FirebaseUserPrincipal;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Lazy;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.security.SecureRandom;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Slf4j
@Service
public class GroupServiceImpl implements GroupService {

    private final GroupRepository groupRepository;
    private final GroupMemberRepository groupMemberRepository;
    private final GroupMapper groupMapper;
    private final CourseService courseService;
    private final UserService userService;

    @Lazy
    @Autowired
    private RegistrationService registrationService;

    public GroupServiceImpl(GroupRepository groupRepository, GroupMemberRepository groupMemberRepository,
                           GroupMapper groupMapper, CourseService courseService, UserService userService) {
        this.groupRepository = groupRepository;
        this.groupMemberRepository = groupMemberRepository;
        this.groupMapper = groupMapper;
        this.courseService = courseService;
        this.userService = userService;
    }

    private static final String ALPHANUMERIC = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    private static final int INVITE_CODE_LENGTH = 8;
    private static final int MAX_RETRY = 3;

    private final SecureRandom random = new SecureRandom();

    @Override
    @Transactional
    public GroupResponse createGroup(CreateGroupRequest request, FirebaseUserPrincipal principal) {
        if (principal.getRole() != Role.STUDENT) {
            throw new AppException(ErrorCode.ACCESS_DENIED);
        }
        requireCourseVisibility(request.getCourseId(), principal);
        CourseResponse course = courseService.get(request.getCourseId());

        if (!"active".equals(course.getStatus())) {
            throw new AppException(ErrorCode.VALIDATION_FAILED, "Course is not active");
        }

        if (groupRepository.existsMembershipInCourse(principal.getUid(), request.getCourseId())) {
            throw new AppException(ErrorCode.ALREADY_IN_GROUP_OF_COURSE);
        }

        String inviteCode = generateUniqueInviteCode(request.getCourseId());

        GroupEntity group = GroupEntity.builder()
                .id(UUID.randomUUID())
                .name(request.getName())
                .courseId(request.getCourseId())
                .leaderId(principal.getUid())
                .inviteCode(inviteCode)
                .status(GroupStatus.FORMING)
                .build();

        GroupEntity saved = groupRepository.save(group);

        GroupMemberEntity leaderMember = GroupMemberEntity.builder()
                .groupId(saved.getId())
                .userId(principal.getUid())
                .courseId(saved.getCourseId())
                .role(GroupMemberRole.LEADER)
                .joinedAt(java.time.Instant.now())
                .build();
        groupMemberRepository.save(leaderMember);

        return buildGroupResponse(saved);
    }

    @Override
    @Transactional(readOnly = true)
    public GroupResponse getGroup(UUID id, FirebaseUserPrincipal principal) {
        GroupEntity group = loadGroupOrThrow(id);
        requireMembership(group.getId(), principal.getUid());
        return buildGroupResponse(group);
    }

    @Override
    @Transactional(readOnly = true)
    public List<GroupSummaryResponse> getMyGroups(FirebaseUserPrincipal principal) {
        List<GroupEntity> groups = groupRepository.findByMemberId(principal.getUid());

        // BC-5: single aggregation query instead of N count queries
        List<UUID> groupIds = groups.stream().map(GroupEntity::getId).toList();
        Map<UUID, Long> memberCountMap = groupRepository.countMembersBatch(groupIds).stream()
                .collect(java.util.stream.Collectors.toMap(
                        row -> (UUID) row[0],
                        row -> (Long) row[1]
                ));

        return groups.stream()
                .map(g -> groupMapper.toSummary(g, memberCountMap.getOrDefault(g.getId(), 0L).intValue()))
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public List<GroupSummaryResponse> getGroupsByCourse(UUID courseId, FirebaseUserPrincipal principal) {
        requireCourseVisibility(courseId, principal);
        return toSummaries(groupRepository.findByCourseId(courseId));
    }

    @Override
    @Transactional(readOnly = true)
    public List<GroupSummaryResponse> getOpenGroupsByCourse(UUID courseId, FirebaseUserPrincipal principal) {
        requireCourseVisibility(courseId, principal);
        List<GroupEntity> groups = groupRepository.findByCourseIdAndStatus(courseId, GroupStatus.FORMING);
        CourseResponse course = courseService.get(courseId);
        return toSummaries(groups).stream()
                .filter(group -> group.getMemberCount() < course.getMaxGroupSize())
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public GroupResponse previewByInviteCode(String inviteCode, FirebaseUserPrincipal principal) {
        GroupEntity group = groupRepository.findByInviteCode(inviteCode.trim().toUpperCase())
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_INVITE_CODE_INVALID));
        requireCourseVisibility(group.getCourseId(), principal);
        return buildGroupResponse(group);
    }

    @Override
    @Transactional
    public GroupResponse updateGroup(UUID id, UpdateGroupRequest request, FirebaseUserPrincipal principal) {
        GroupEntity group = loadGroupOrThrow(id);
        requireLeaderOrAdmin(group, principal);
        group.setName(request.getName().trim());
        return buildGroupResponse(groupRepository.save(group));
    }

    @Override
    @Transactional
    public GroupResponse joinByCode(JoinByCodeRequest request, FirebaseUserPrincipal principal) {
        if (principal.getRole() != Role.STUDENT) {
            throw new AppException(ErrorCode.ACCESS_DENIED);
        }
        GroupEntity existing = groupRepository.findByInviteCode(request.getInviteCode())
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_INVITE_CODE_INVALID));
        GroupEntity group = groupRepository.findByIdWithLock(existing.getId())
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));
        requireCourseVisibility(group.getCourseId(), principal);
        CourseResponse course = courseService.get(group.getCourseId());

        if (!GroupStatus.FORMING.equals(group.getStatus())) {
            throw new AppException(ErrorCode.VALIDATION_FAILED, "Group is not open for joining");
        }

        if (groupRepository.existsMembershipInCourse(principal.getUid(), group.getCourseId())) {
            throw new AppException(ErrorCode.ALREADY_IN_GROUP_OF_COURSE);
        }

        int currentSize = groupMemberRepository.countByGroupId(group.getId());
        if (currentSize >= course.getMaxGroupSize()) {
            throw new AppException(ErrorCode.GROUP_FULL);
        }

        GroupMemberEntity member = GroupMemberEntity.builder()
                .groupId(group.getId())
                .userId(principal.getUid())
                .courseId(group.getCourseId())
                .role(GroupMemberRole.MEMBER)
                .joinedAt(java.time.Instant.now())
                .build();
        groupMemberRepository.save(member);

        return buildGroupResponse(group);
    }

    @Override
    @Transactional
    public void kickMember(UUID groupId, String userId, FirebaseUserPrincipal principal) {
        GroupEntity group = loadGroupOrThrow(groupId);
        requireLeader(group, principal.getUid());

        if (group.getLeaderId().equals(userId)) {
            throw new AppException(ErrorCode.LEADER_CANNOT_LEAVE);
        }

        if (!groupMemberRepository.existsByGroupIdAndUserId(groupId, userId)) {
            throw new AppException(ErrorCode.NOT_GROUP_MEMBER);
        }

        groupMemberRepository.deleteByGroupIdAndUserId(groupId, userId);
    }

    @Override
    @Transactional
    public void leaveGroup(UUID groupId, FirebaseUserPrincipal principal) {
        GroupEntity group = loadGroupOrThrow(groupId);
        requireMembership(groupId, principal.getUid());

        if (group.getLeaderId().equals(principal.getUid())) {
            throw new AppException(ErrorCode.LEADER_CANNOT_LEAVE);
        }

        groupMemberRepository.deleteByGroupIdAndUserId(groupId, principal.getUid());
    }

    @Override
    @Transactional
    public GroupResponse transferLeader(UUID groupId, TransferLeaderRequest request, FirebaseUserPrincipal principal) {
        GroupEntity group = loadGroupOrThrow(groupId);
        requireLeader(group, principal.getUid());

        if (!groupMemberRepository.existsByGroupIdAndUserId(groupId, request.getNewLeaderId())) {
            throw new AppException(ErrorCode.CANNOT_TRANSFER_TO_NON_MEMBER);
        }

        GroupMemberEntity oldLeader = groupMemberRepository
                .findByGroupIdAndUserId(groupId, principal.getUid())
                .orElseThrow(() -> new AppException(ErrorCode.NOT_GROUP_MEMBER));
        oldLeader.setRole(GroupMemberRole.MEMBER);
        groupMemberRepository.save(oldLeader);

        GroupMemberEntity newLeader = groupMemberRepository
                .findByGroupIdAndUserId(groupId, request.getNewLeaderId())
                .orElseThrow(() -> new AppException(ErrorCode.NOT_GROUP_MEMBER));
        newLeader.setRole(GroupMemberRole.LEADER);
        groupMemberRepository.save(newLeader);

        group.setLeaderId(request.getNewLeaderId());
        GroupEntity saved = groupRepository.save(group);

        return buildGroupResponse(saved);
    }

    @Override
    @Transactional
    public void deleteGroup(UUID groupId, FirebaseUserPrincipal principal) {
        GroupEntity group = loadGroupOrThrow(groupId);
        requireLeader(group, principal.getUid());

        if (registrationService.hasActiveRegistration(groupId)) {
            throw new AppException(ErrorCode.GROUP_HAS_ACTIVE_REGISTRATION);
        }

        groupRepository.delete(group);
    }

    // ----- helpers -----

    private String generateUniqueInviteCode(UUID courseId) {
        for (int i = 0; i < MAX_RETRY; i++) {
            String code = generateCode();
            if (!groupRepository.existsByInviteCode(code)) {
                return code;
            }
        }
        throw new AppException(ErrorCode.GROUP_INVITE_CODE_EXISTS);
    }

    private String generateCode() {
        StringBuilder sb = new StringBuilder(INVITE_CODE_LENGTH);
        for (int i = 0; i < INVITE_CODE_LENGTH; i++) {
            sb.append(ALPHANUMERIC.charAt(random.nextInt(ALPHANUMERIC.length())));
        }
        return sb.toString();
    }

    private GroupEntity loadGroupOrThrow(UUID id) {
        return groupRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));
    }

    private void requireLeader(GroupEntity group, String userId) {
        if (!group.getLeaderId().equals(userId)) {
            throw new AppException(ErrorCode.NOT_GROUP_LEADER);
        }
    }

    private void requireLeaderOrAdmin(GroupEntity group, FirebaseUserPrincipal principal) {
        if (principal.getRole() == Role.ADMIN || group.getLeaderId().equals(principal.getUid())) {
            return;
        }
        throw new AppException(ErrorCode.NOT_GROUP_LEADER);
    }

    private void requireMembership(UUID groupId, String userId) {
        if (!groupMemberRepository.existsByGroupIdAndUserId(groupId, userId)) {
            throw new AppException(ErrorCode.NOT_GROUP_MEMBER);
        }
    }

    private void requireCourseVisibility(UUID courseId, FirebaseUserPrincipal principal) {
        if (principal.getRole() == Role.ADMIN) return;
        if (principal.getRole() == Role.LECTURER && courseService.isLecturerOfCourse(courseId, principal.getUid())) {
            return;
        }
        if (principal.getRole() == Role.STUDENT) {
            UserResponse user = userService.getByUid(principal.getUid());
            if (courseService.mssvIsEnrolled(courseId, user.getMssv())) {
                return;
            }
        }
        throw new AppException(ErrorCode.ACCESS_DENIED);
    }

    private List<GroupSummaryResponse> toSummaries(List<GroupEntity> groups) {
        if (groups.isEmpty()) {
            return List.of();
        }
        List<UUID> groupIds = groups.stream().map(GroupEntity::getId).toList();
        Map<UUID, Long> memberCountMap = groupRepository.countMembersBatch(groupIds).stream()
                .collect(java.util.stream.Collectors.toMap(
                        row -> (UUID) row[0],
                        row -> (Long) row[1]
                ));
        List<GroupMemberEntity> members = groupMemberRepository.findByGroupIdInOrderByJoinedAtAsc(groupIds);
        List<String> memberUids = members.stream()
                .map(GroupMemberEntity::getUserId)
                .distinct()
                .toList();
        Map<String, UserSummaryResponse> summaryMap = userService.getUserSummaries(memberUids);
        Map<UUID, List<GroupMemberResponse>> membersMap = members.stream()
                .collect(java.util.stream.Collectors.groupingBy(
                        GroupMemberEntity::getGroupId,
                        java.util.stream.Collectors.mapping(
                                member -> toMemberResponse(member, summaryMap.get(member.getUserId())),
                                java.util.stream.Collectors.toList()
                        )
                ));
        return groups.stream()
                .map(g -> {
                    GroupSummaryResponse summary = groupMapper.toSummary(
                            g, memberCountMap.getOrDefault(g.getId(), 0L).intValue());
                    summary.setMembers(membersMap.getOrDefault(g.getId(), List.of()));
                    return summary;
                })
                .toList();
    }

    private GroupMemberResponse toMemberResponse(GroupMemberEntity member, UserSummaryResponse user) {
        return GroupMemberResponse.builder()
                .userId(member.getUserId())
                .displayName(user != null ? user.getDisplayName() : null)
                .avatarUrl(user != null ? user.getAvatarUrl() : null)
                .role(member.getRole())
                .joinedAt(member.getJoinedAt())
                .build();
    }

    private GroupResponse buildGroupResponse(GroupEntity entity) {
        List<GroupMemberEntity> members = groupMemberRepository.findByGroupId(entity.getId());

        // Batch-fetch all member summaries in a single query (fixes N+1)
        List<String> memberUids = members.stream().map(GroupMemberEntity::getUserId).toList();
        Map<String, UserSummaryResponse> summaryMap = userService.getUserSummaries(memberUids);

        List<GroupMemberResponse> memberResponses = members.stream()
                .map(m -> {
                    UserSummaryResponse user = summaryMap.get(m.getUserId());
                    return GroupMemberResponse.builder()
                            .userId(m.getUserId())
                            .displayName(user != null ? user.getDisplayName() : null)
                            .avatarUrl(user != null ? user.getAvatarUrl() : null)
                            .role(m.getRole())
                            .joinedAt(m.getJoinedAt())
                            .build();
                })
                .toList();

        return GroupResponse.builder()
                .id(entity.getId())
                .name(entity.getName())
                .courseId(entity.getCourseId())
                .leaderId(entity.getLeaderId())
                .inviteCode(entity.getInviteCode())
                .status(entity.getStatus())
                .members(memberResponses)
                .createdAt(entity.getCreatedAt())
                .updatedAt(entity.getUpdatedAt())
                .build();
    }
}
