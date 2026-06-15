package com.doan.backend.modules.staff.service;

import com.doan.backend.common.dto.PageResponse;
import com.doan.backend.modules.staff.dto.response.CourseWorkflowOverviewResponse;
import com.doan.backend.modules.staff.dto.response.ExportFileResponse;
import com.doan.backend.modules.staff.dto.response.GroupAuditRowResponse;
import com.doan.backend.modules.staff.dto.response.StaffDashboardSummaryResponse;
import com.doan.backend.security.FirebaseUserPrincipal;

import java.util.UUID;

public interface StaffWorkflowService {

    StaffDashboardSummaryResponse getDashboardSummary(
            FirebaseUserPrincipal principal,
            String semester,
            String academicYear);

    CourseWorkflowOverviewResponse getCourseWorkflow(UUID courseId, FirebaseUserPrincipal principal);

    PageResponse<GroupAuditRowResponse> getCourseGroups(
            UUID courseId,
            FirebaseUserPrincipal principal,
            int page,
            int size);

    ExportFileResponse exportTopics(UUID courseId, FirebaseUserPrincipal principal);

    ExportFileResponse exportGroups(UUID courseId, FirebaseUserPrincipal principal);

    ExportFileResponse exportRoster(UUID courseId, FirebaseUserPrincipal principal);
}
