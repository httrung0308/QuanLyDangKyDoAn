package com.doan.backend.modules.staff.service;

import com.doan.backend.common.dto.PageResponse;
import com.doan.backend.modules.staff.dto.response.CourseWorkflowOverviewResponse;
import com.doan.backend.security.FirebaseUserPrincipal;

public interface StaffDashboardCourseService {

    PageResponse<CourseWorkflowOverviewResponse> getCourses(
            FirebaseUserPrincipal principal,
            String semester,
            String academicYear,
            int page,
            int size);
}
