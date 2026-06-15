package com.doan.backend.modules.staff.dto.response;

import java.util.List;

public record StaffDashboardSummaryResponse(
        long activeCourses,
        long totalTopics,
        long pendingCustomTopics,
        long formingGroups,
        long registeredGroups,
        List<DistributionItemResponse> topicStatusCounts,
        List<DistributionItemResponse> groupStatusCounts,
        List<DistributionItemResponse> registrationStatusCounts
) {
}
