package com.doan.backend.modules.staff.dto.response;

import java.util.List;
import java.util.UUID;

public record CourseWorkflowOverviewResponse(
        UUID courseId,
        String courseName,
        String courseCode,
        String semester,
        String academicYear,
        long totalTopics,
        long pendingCustomTopics,
        long formingGroups,
        long registeredGroups,
        long approvedRegistrations,
        List<DistributionItemResponse> topicStatusCounts,
        List<DistributionItemResponse> groupStatusCounts,
        List<DistributionItemResponse> registrationStatusCounts
) {
}
