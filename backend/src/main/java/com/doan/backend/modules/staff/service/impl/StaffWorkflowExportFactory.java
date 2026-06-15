package com.doan.backend.modules.staff.service.impl;

import com.doan.backend.common.enums.Role;
import com.doan.backend.modules.course.entity.CourseEntity;
import com.doan.backend.modules.group.entity.GroupEntity;
import com.doan.backend.modules.group.entity.GroupMemberEntity;
import com.doan.backend.modules.group.repository.GroupMemberRepository;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.modules.registration.entity.RegistrationEntity;
import com.doan.backend.modules.registration.entity.RegistrationStatus;
import com.doan.backend.modules.registration.repository.RegistrationRepository;
import com.doan.backend.modules.staff.dto.response.ExportFileResponse;
import com.doan.backend.modules.staff.export.StaffSpreadsheetWriter;
import com.doan.backend.modules.topic.repository.TopicRepository;
import com.doan.backend.modules.user.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.function.Function;
import java.util.stream.Collectors;

@Component
@RequiredArgsConstructor
class StaffWorkflowExportFactory {

    private static final String XLSX = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
    private static final List<String> ACTIVE_REGISTRATION_STATUSES = List.of(
            RegistrationStatus.PENDING,
            RegistrationStatus.APPROVED);

    private final TopicRepository topicRepository;
    private final GroupRepository groupRepository;
    private final GroupMemberRepository groupMemberRepository;
    private final RegistrationRepository registrationRepository;
    private final UserRepository userRepository;
    private final StaffSpreadsheetWriter spreadsheetWriter;
    private final StaffGroupAuditRowFactory groupAuditRowFactory;

    ExportFileResponse topics(CourseEntity course) {
        var rows = topicRepository.findAllByCourseId(course.getId()).stream()
                .map(t -> List.of(t.getId().toString(), t.getTitle(), t.getStatus(), t.getLecturerId(),
                        String.valueOf(t.getMaxGroups()), String.valueOf(t.getCurrentGroups())))
                .toList();
        return export("topics-" + safeBasename(course.getCode()) + ".xlsx", "Topics",
                List.of("ID", "Title", "Status", "Lecturer", "Max groups", "Current groups"), rows);
    }

    ExportFileResponse groups(CourseEntity course) {
        var groups = groupRepository.findByCourseId(course.getId());
        var groupIds = groups.stream().map(GroupEntity::getId).toList();
        var registrations = groupIds.isEmpty() ? List.<RegistrationEntity>of()
                : registrationRepository.findByGroupIdInAndStatusIn(groupIds, ACTIVE_REGISTRATION_STATUSES);
        var rows = groupAuditRowFactory.rows(groups, registrations)
                .stream()
                .map(g -> List.of(g.id().toString(), g.name(), g.status(), value(g.leaderDisplayName()),
                        String.valueOf(g.memberCount()), value(g.registrationStatus()), value(g.topicTitle())))
                .toList();
        return export("groups-" + safeBasename(course.getCode()) + ".xlsx", "Groups",
                List.of("ID", "Name", "Status", "Leader", "Member count", "Registration", "Topic"), rows);
    }

    ExportFileResponse roster(CourseEntity course) {
        Set<String> groupedUserIds = groupedUserIds(course);
        Map<String, com.doan.backend.modules.user.entity.UserEntity> studentsByMssv = course.getEnrolledMssv().isEmpty()
                ? Map.of()
                : userRepository.findByRoleAndMssvIn(Role.STUDENT, course.getEnrolledMssv())
                .stream()
                .collect(Collectors.toMap(com.doan.backend.modules.user.entity.UserEntity::getMssv,
                        Function.identity(), (a, b) -> a));
        var rows = course.getEnrolledMssv().stream()
                .map(mssv -> {
                    var user = studentsByMssv.get(mssv);
                    if (user == null) {
                        return List.of(mssv, "", "ungrouped");
                    }
                    return List.of(mssv, value(user.getDisplayName()),
                            groupedUserIds.contains(user.getId()) ? "grouped" : "ungrouped");
                })
                .toList();
        return export("roster-" + safeBasename(course.getCode()) + ".xlsx", "Roster",
                List.of("MSSV", "Name", "Grouping status"), rows);
    }

    private ExportFileResponse export(String filename, String sheet, List<String> headers, List<List<String>> rows) {
        return new ExportFileResponse(filename, XLSX, spreadsheetWriter.write(sheet, headers, rows));
    }

    private Set<String> groupedUserIds(CourseEntity course) {
        var groupIds = groupRepository.findByCourseId(course.getId()).stream().map(GroupEntity::getId).toList();
        if (groupIds.isEmpty()) {
            return Set.of();
        }
        return groupMemberRepository.findByGroupIdInOrderByJoinedAtAsc(groupIds).stream()
                .map(GroupMemberEntity::getUserId)
                .collect(Collectors.toSet());
    }

    private String value(String value) {
        return value == null ? "" : value;
    }

    private String safeBasename(String value) {
        String safe = value == null ? "course" : value.replaceAll("[^A-Za-z0-9._-]", "-");
        safe = safe.replaceAll("-+", "-").replaceAll("^-|-$", "");
        return safe.isBlank() ? "course" : safe;
    }
}
