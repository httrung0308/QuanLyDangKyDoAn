package com.doan.backend.modules.staff.service.impl;

import com.doan.backend.common.dto.PageResponse;
import com.doan.backend.common.enums.Role;
import com.doan.backend.modules.course.entity.CourseEntity;
import com.doan.backend.modules.course.entity.CourseStatus;
import com.doan.backend.modules.course.repository.CourseRepository;
import com.doan.backend.modules.group.entity.GroupStatus;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.modules.registration.entity.RegistrationStatus;
import com.doan.backend.modules.registration.repository.RegistrationRepository;
import com.doan.backend.modules.staff.dto.response.CourseWorkflowOverviewResponse;
import com.doan.backend.modules.staff.dto.response.DistributionItemResponse;
import com.doan.backend.modules.staff.service.StaffDashboardCourseService;
import com.doan.backend.modules.topic.entity.TopicStatus;
import com.doan.backend.modules.topic.repository.TopicRepository;
import com.doan.backend.security.FirebaseUserPrincipal;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class StaffDashboardCourseServiceImpl implements StaffDashboardCourseService {

    private static final int MAX_PAGE_SIZE = 100;

    private final CourseRepository courseRepository;
    private final TopicRepository topicRepository;
    private final GroupRepository groupRepository;
    private final RegistrationRepository registrationRepository;

    @Override
    public PageResponse<CourseWorkflowOverviewResponse> getCourses(
            FirebaseUserPrincipal principal,
            String semester,
            String academicYear,
            int page,
            int size) {
        var pageable = PageRequest.of(Math.max(page, 0), Math.min(Math.max(size, 1), MAX_PAGE_SIZE));
        Page<CourseEntity> courses = principal.getRole() == Role.ADMIN
                ? courseRepository.search(semester, academicYear, CourseStatus.ACTIVE, pageable)
                : courseRepository.findByLecturerIdAndStatus(
                        principal.getUid(), CourseStatus.ACTIVE, semester, academicYear, pageable);
        var courseIds = courses.getContent().stream().map(CourseEntity::getId).toList();
        if (courseIds.isEmpty()) return PageResponse.of(courses, this::emptyOverview);
        var topicCounts = grouped(topicRepository.countStatusByCourseIdsGrouped(courseIds));
        var groupCounts = grouped(groupRepository.countStatusByCourseIdsGrouped(courseIds));
        var registrationCounts = grouped(registrationRepository.countStatusByCourseIdsGrouped(courseIds));
        var customPending = counts(topicRepository.countCustomByCourseIdsAndStatusGrouped(courseIds, TopicStatus.PENDING));
        return PageResponse.of(courses, course -> overview(
                course, topicCounts.getOrDefault(course.getId(), Map.of()),
                groupCounts.getOrDefault(course.getId(), Map.of()),
                registrationCounts.getOrDefault(course.getId(), Map.of()),
                customPending.getOrDefault(course.getId(), 0L)));
    }

    private CourseWorkflowOverviewResponse overview(
            CourseEntity course,
            Map<String, Long> topics,
            Map<String, Long> groups,
            Map<String, Long> registrations,
            long pendingCustomTopics) {
        return new CourseWorkflowOverviewResponse(
                course.getId(), course.getName(), course.getCode(), course.getSemester(), course.getAcademicYear(),
                topics.values().stream().mapToLong(Long::longValue).sum(), pendingCustomTopics,
                groups.getOrDefault(GroupStatus.FORMING, 0L), groups.getOrDefault(GroupStatus.REGISTERED, 0L),
                registrations.getOrDefault(RegistrationStatus.APPROVED, 0L),
                distribution(topics), distribution(groups), distribution(registrations));
    }

    private CourseWorkflowOverviewResponse emptyOverview(CourseEntity course) {
        return overview(course, Map.of(), Map.of(), Map.of(), 0);
    }

    private Map<UUID, Map<String, Long>> grouped(List<Object[]> rows) {
        Map<UUID, Map<String, Long>> grouped = new HashMap<>();
        rows.forEach(row -> grouped.computeIfAbsent((UUID) row[0], key -> new HashMap<>())
                .put((String) row[1], ((Number) row[2]).longValue()));
        return grouped;
    }

    private Map<UUID, Long> counts(List<Object[]> rows) {
        Map<UUID, Long> counts = new HashMap<>();
        rows.forEach(row -> counts.put((UUID) row[0], ((Number) row[1]).longValue()));
        return counts;
    }

    private List<DistributionItemResponse> distribution(Map<String, Long> counts) {
        return counts.entrySet().stream().sorted(Map.Entry.comparingByKey())
                .map(entry -> new DistributionItemResponse(entry.getKey(), entry.getValue()))
                .toList();
    }
}
