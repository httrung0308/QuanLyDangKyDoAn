package com.doan.backend.modules.staff.service.impl;

import com.doan.backend.common.dto.PageResponse;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.course.entity.CourseEntity;
import com.doan.backend.modules.group.entity.GroupEntity;
import com.doan.backend.modules.group.entity.GroupMemberEntity;
import com.doan.backend.modules.group.repository.GroupMemberRepository;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.modules.registration.entity.RegistrationEntity;
import com.doan.backend.modules.registration.repository.RegistrationRepository;
import com.doan.backend.modules.staff.dto.response.GroupAuditDetailResponse;
import com.doan.backend.modules.staff.dto.response.GroupMemberAuditResponse;
import com.doan.backend.modules.staff.dto.response.GroupRegistrationAuditResponse;
import com.doan.backend.modules.staff.dto.response.UngroupedStudentResponse;
import com.doan.backend.modules.staff.service.StaffGroupOversightService;
import com.doan.backend.modules.topic.entity.TopicEntity;
import com.doan.backend.modules.topic.repository.TopicRepository;
import com.doan.backend.modules.user.dto.response.UserResponse;
import com.doan.backend.modules.user.dto.response.UserSummaryResponse;
import com.doan.backend.modules.user.service.UserService;
import com.doan.backend.security.FirebaseUserPrincipal;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class StaffGroupOversightServiceImpl implements StaffGroupOversightService {

    private static final int MAX_PAGE_SIZE = 100;

    private final StaffCourseVisibilityService visibilityService;
    private final GroupRepository groupRepository;
    private final GroupMemberRepository memberRepository;
    private final RegistrationRepository registrationRepository;
    private final TopicRepository topicRepository;
    private final UserService userService;

    @Override
    public GroupAuditDetailResponse getGroupDetail(
            UUID courseId,
            UUID groupId,
            FirebaseUserPrincipal principal) {
        visibilityService.requireVisibleCourse(courseId, principal);
        GroupEntity group = groupRepository.findById(groupId)
                .filter(found -> courseId.equals(found.getCourseId()))
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));
        var members = memberRepository.findByGroupIdOrderByJoinedAtAsc(groupId);
        Map<String, UserSummaryResponse> users = userService.getUserSummaries(
                members.stream().map(member -> member.getUserId()).toList());
        List<RegistrationEntity> registrations = registrationRepository.findByGroupIdOrderBySubmittedAtDesc(groupId);
        Map<UUID, TopicEntity> topics = topicRepository.findAllById(
                        registrations.stream().map(RegistrationEntity::getTopicId).distinct().toList())
                .stream().collect(Collectors.toMap(TopicEntity::getId, Function.identity()));
        return new GroupAuditDetailResponse(
                group.getId(),
                group.getName(),
                group.getLeaderId(),
                displayName(users.get(group.getLeaderId())),
                group.getStatus(),
                members.stream().map(member -> {
                    UserSummaryResponse user = users.get(member.getUserId());
                    return new GroupMemberAuditResponse(
                            member.getUserId(), displayName(user), user == null ? null : user.getMssv(),
                            member.getRole(), member.getJoinedAt());
                }).toList(),
                registrations.stream().map(registration -> {
                    TopicEntity topic = topics.get(registration.getTopicId());
                    return new GroupRegistrationAuditResponse(
                            registration.getId(), registration.getTopicId(), topic == null ? null : topic.getTitle(),
                            registration.getStatus(), registration.getRejectionReason(),
                            registration.getSubmittedAt(), registration.getReviewedAt());
                }).toList());
    }

    @Override
    public PageResponse<UngroupedStudentResponse> getUngroupedStudents(
            UUID courseId,
            FirebaseUserPrincipal principal,
            int page,
            int size) {
        CourseEntity course = visibilityService.requireVisibleCourse(courseId, principal);
        List<GroupEntity> groups = groupRepository.findByCourseId(courseId);
        List<GroupMemberEntity> members = groups.isEmpty() ? List.of()
                : memberRepository.findByGroupIdInOrderByJoinedAtAsc(groups.stream().map(GroupEntity::getId).toList());
        Set<String> groupedMssv = members.isEmpty() ? Set.of() : userService.getUserSummaries(
                        members.stream().map(member -> member.getUserId()).toList())
                .values().stream().map(UserSummaryResponse::getMssv).filter(java.util.Objects::nonNull).collect(Collectors.toSet());
        List<String> ungrouped = course.getEnrolledMssv().stream()
                .filter(mssv -> !groupedMssv.contains(mssv))
                .toList();
        int boundedPage = Math.max(page, 0);
        int boundedSize = Math.min(Math.max(size, 1), MAX_PAGE_SIZE);
        int from = Math.min(boundedPage * boundedSize, ungrouped.size());
        int to = Math.min(from + boundedSize, ungrouped.size());
        List<String> pageMssv = ungrouped.subList(from, to);
        Map<String, UserResponse> students = userService.getStudentsByMssv(pageMssv);
        return PageResponse.<UngroupedStudentResponse>builder()
                .items(pageMssv.stream().map(mssv -> studentResponse(mssv, students.get(mssv))).toList())
                .page(boundedPage)
                .size(boundedSize)
                .totalElements((long) ungrouped.size())
                .totalPages((int) Math.ceil((double) ungrouped.size() / boundedSize))
                .hasNext(to < ungrouped.size())
                .hasPrevious(boundedPage > 0)
                .build();
    }

    private UngroupedStudentResponse studentResponse(String mssv, UserResponse user) {
        return user == null
                ? new UngroupedStudentResponse(null, mssv, "Chua co ho so", false)
                : new UngroupedStudentResponse(user.getId(), mssv, user.getDisplayName(), user.getIsActive());
    }

    private String displayName(UserSummaryResponse user) {
        return user == null ? null : user.getDisplayName();
    }
}
