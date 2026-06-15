package com.doan.backend.modules.staff.service.impl;

import com.doan.backend.common.dto.PageResponse;
import com.doan.backend.common.enums.Role;
import com.doan.backend.modules.course.entity.CourseEntity;
import com.doan.backend.modules.course.entity.CourseStatus;
import com.doan.backend.modules.course.repository.CourseRepository;
import com.doan.backend.modules.group.entity.GroupEntity;
import com.doan.backend.modules.group.entity.GroupStatus;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.modules.registration.entity.RegistrationEntity;
import com.doan.backend.modules.registration.entity.RegistrationStatus;
import com.doan.backend.modules.registration.repository.RegistrationRepository;
import com.doan.backend.modules.staff.dto.response.CourseWorkflowOverviewResponse;
import com.doan.backend.modules.staff.dto.response.DistributionItemResponse;
import com.doan.backend.modules.staff.dto.response.ExportFileResponse;
import com.doan.backend.modules.staff.dto.response.GroupAuditRowResponse;
import com.doan.backend.modules.staff.dto.response.StaffDashboardSummaryResponse;
import com.doan.backend.modules.staff.service.StaffWorkflowService;
import com.doan.backend.modules.topic.entity.TopicEntity;
import com.doan.backend.modules.topic.entity.TopicStatus;
import com.doan.backend.modules.topic.repository.TopicRepository;
import com.doan.backend.security.FirebaseUserPrincipal;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class StaffWorkflowServiceImpl implements StaffWorkflowService {

    private static final int MAX_PAGE_SIZE = 100;
    private static final int COURSE_PAGE_SIZE = 500;
    private static final List<String> ACTIVE_REGISTRATION_STATUSES = List.of(
            RegistrationStatus.PENDING,
            RegistrationStatus.APPROVED);

    private final CourseRepository courseRepository;
    private final TopicRepository topicRepository;
    private final GroupRepository groupRepository;
    private final RegistrationRepository registrationRepository;
    private final StaffGroupAuditRowFactory groupAuditRowFactory;
    private final StaffWorkflowExportFactory exportFactory;
    private final StaffCourseVisibilityService visibilityService;

    @Override
    public StaffDashboardSummaryResponse getDashboardSummary(
            FirebaseUserPrincipal principal,
            String semester,
            String academicYear) {
        List<CourseEntity> courses = visibleCourses(principal, semester, academicYear);
        List<UUID> courseIds = courses.stream().map(CourseEntity::getId).toList();
        Map<String, Long> topicCounts = courseIds.isEmpty() ? Map.of() : statusCounts(topicRepository.countStatusByCourseIds(courseIds));
        Map<String, Long> groupCounts = courseIds.isEmpty() ? Map.of() : statusCounts(groupRepository.countStatusByCourseIds(courseIds));
        Map<String, Long> registrationCounts = courseIds.isEmpty() ? Map.of()
                : statusCounts(registrationRepository.countStatusByCourseIds(courseIds));
        return new StaffDashboardSummaryResponse(
                courses.size(),
                courseIds.isEmpty() ? 0 : topicRepository.countByCourseIdIn(courseIds),
                courseIds.isEmpty() ? 0 : topicRepository.countCustomByCourseIdsAndStatus(courseIds, TopicStatus.PENDING),
                groupCounts.getOrDefault(GroupStatus.FORMING, 0L),
                groupCounts.getOrDefault(GroupStatus.REGISTERED, 0L),
                distribution(topicCounts),
                distribution(groupCounts),
                distribution(registrationCounts));
    }

    @Override
    public CourseWorkflowOverviewResponse getCourseWorkflow(UUID courseId, FirebaseUserPrincipal principal) {
        CourseSnapshot s = snapshot(visibilityService.requireVisibleCourse(courseId, principal));
        return new CourseWorkflowOverviewResponse(
                s.course().getId(),
                s.course().getName(),
                s.course().getCode(),
                s.course().getSemester(),
                s.course().getAcademicYear(),
                s.topics().size(),
                count(s.topics(), t -> TopicStatus.PENDING.equals(t.getStatus()) && Boolean.TRUE.equals(t.getIsCustom())),
                count(s.groups(), g -> GroupStatus.FORMING.equals(g.getStatus())),
                count(s.groups(), g -> GroupStatus.REGISTERED.equals(g.getStatus())),
                count(s.registrations(), r -> RegistrationStatus.APPROVED.equals(r.getStatus())),
                distribution(s.topics().stream().map(TopicEntity::getStatus).toList()),
                distribution(s.groups().stream().map(GroupEntity::getStatus).toList()),
                distribution(s.registrations().stream().map(RegistrationEntity::getStatus).toList()));
    }

    @Override
    public PageResponse<GroupAuditRowResponse> getCourseGroups(
            UUID courseId,
            FirebaseUserPrincipal principal,
            int page,
            int size) {
        visibilityService.requireVisibleCourse(courseId, principal);
        var groupPage = groupRepository.findByCourseId(courseId, PageRequest.of(Math.max(page, 0), clampSize(size)));
        var groupIds = groupPage.getContent().stream().map(GroupEntity::getId).toList();
        var registrations = groupIds.isEmpty() ? List.<RegistrationEntity>of()
                : registrationRepository.findByGroupIdInAndStatusIn(groupIds, ACTIVE_REGISTRATION_STATUSES);
        var rows = groupAuditRowFactory.rows(groupPage.getContent(), registrations);
        return PageResponse.<GroupAuditRowResponse>builder()
                .items(rows)
                .page(groupPage.getNumber())
                .size(groupPage.getSize())
                .totalElements(groupPage.getTotalElements())
                .totalPages(groupPage.getTotalPages())
                .hasNext(groupPage.hasNext())
                .hasPrevious(groupPage.hasPrevious())
                .build();
    }

    @Override
    public ExportFileResponse exportTopics(UUID courseId, FirebaseUserPrincipal principal) {
        return exportFactory.topics(visibilityService.requireVisibleCourse(courseId, principal));
    }

    @Override
    public ExportFileResponse exportGroups(UUID courseId, FirebaseUserPrincipal principal) {
        return exportFactory.groups(visibilityService.requireVisibleCourse(courseId, principal));
    }

    @Override
    public ExportFileResponse exportRoster(UUID courseId, FirebaseUserPrincipal principal) {
        return exportFactory.roster(visibilityService.requireVisibleCourse(courseId, principal));
    }

    private List<CourseEntity> visibleCourses(FirebaseUserPrincipal principal, String semester, String academicYear) {
        var courses = new java.util.ArrayList<CourseEntity>();
        Pageable page = PageRequest.of(0, COURSE_PAGE_SIZE);
        org.springframework.data.domain.Page<CourseEntity> result;
        do {
            result = principal.getRole() == Role.ADMIN
                    ? courseRepository.search(semester, academicYear, CourseStatus.ACTIVE, page)
                    : courseRepository.findByLecturerIdAndStatus(
                            principal.getUid(), CourseStatus.ACTIVE, semester, academicYear, page);
            courses.addAll(result.getContent());
            page = result.nextPageable();
        } while (result.hasNext());
        return courses;
    }

    private CourseSnapshot snapshot(CourseEntity course) {
        return new CourseSnapshot(course, topicRepository.findAllByCourseId(course.getId()),
                groupRepository.findByCourseId(course.getId()), registrationRepository.findByCourseId(course.getId()));
    }

    private int clampSize(int size) {
        return Math.min(Math.max(size, 1), MAX_PAGE_SIZE);
    }

    private <T> long count(List<T> items, java.util.function.Predicate<T> predicate) {
        return items.stream().filter(predicate).count();
    }

    private List<DistributionItemResponse> distribution(List<String> statuses) {
        return statuses.stream().collect(Collectors.groupingBy(Function.identity(), Collectors.counting()))
                .entrySet().stream()
                .sorted(Map.Entry.comparingByKey())
                .map(e -> new DistributionItemResponse(e.getKey(), e.getValue()))
                .toList();
    }

    private List<DistributionItemResponse> distribution(Map<String, Long> statuses) {
        return statuses.entrySet().stream()
                .sorted(Map.Entry.comparingByKey())
                .map(e -> new DistributionItemResponse(e.getKey(), e.getValue()))
                .toList();
    }

    private Map<String, Long> statusCounts(List<Object[]> rows) {
        return rows.stream().collect(Collectors.toMap(row -> (String) row[0], row -> ((Number) row[1]).longValue()));
    }

    private record CourseSnapshot(
            CourseEntity course,
            List<TopicEntity> topics,
            List<GroupEntity> groups,
            List<RegistrationEntity> registrations) {
    }
}
