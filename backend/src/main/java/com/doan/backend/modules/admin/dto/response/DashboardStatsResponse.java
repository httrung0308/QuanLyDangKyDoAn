package com.doan.backend.modules.admin.dto.response;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class DashboardStatsResponse {

    private long students;
    private long lecturers;
    private long activeCourses;
    private long totalTopics;
    private long pendingRegistrations;
    private long totalGroups;
    private long registeredGroups;
}
