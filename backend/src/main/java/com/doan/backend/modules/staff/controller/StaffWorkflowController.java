package com.doan.backend.modules.staff.controller;

import com.doan.backend.common.dto.ApiResponse;
import com.doan.backend.common.dto.PageResponse;
import com.doan.backend.modules.staff.dto.response.CourseWorkflowOverviewResponse;
import com.doan.backend.modules.staff.dto.response.ExportFileResponse;
import com.doan.backend.modules.staff.dto.response.GroupAuditDetailResponse;
import com.doan.backend.modules.staff.dto.response.GroupAuditRowResponse;
import com.doan.backend.modules.staff.dto.response.StaffDashboardSummaryResponse;
import com.doan.backend.modules.staff.dto.response.UngroupedStudentResponse;
import com.doan.backend.modules.staff.service.StaffDashboardCourseService;
import com.doan.backend.modules.staff.service.StaffGroupOversightService;
import com.doan.backend.modules.staff.service.StaffWorkflowService;
import com.doan.backend.security.FirebaseUserPrincipal;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.nio.charset.StandardCharsets;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/staff")
@RequiredArgsConstructor
@PreAuthorize("hasAnyRole('ADMIN','LECTURER')")
public class StaffWorkflowController {

    private final StaffWorkflowService staffWorkflowService;
    private final StaffGroupOversightService staffGroupOversightService;
    private final StaffDashboardCourseService staffDashboardCourseService;

    @GetMapping("/dashboard/summary")
    public ApiResponse<StaffDashboardSummaryResponse> dashboardSummary(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @RequestParam(required = false) String semester,
            @RequestParam(required = false) String academicYear) {
        return ApiResponse.success(staffWorkflowService.getDashboardSummary(principal, semester, academicYear));
    }

    @GetMapping("/dashboard/courses")
    public ApiResponse<PageResponse<CourseWorkflowOverviewResponse>> dashboardCourses(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @RequestParam(required = false) String semester,
            @RequestParam(required = false) String academicYear,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        return ApiResponse.success(staffDashboardCourseService.getCourses(principal, semester, academicYear, page, size));
    }

    @GetMapping("/courses/{courseId}/workflow")
    public ApiResponse<CourseWorkflowOverviewResponse> courseWorkflow(
            @PathVariable UUID courseId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(staffWorkflowService.getCourseWorkflow(courseId, principal));
    }

    @GetMapping("/courses/{courseId}/groups")
    public ApiResponse<PageResponse<GroupAuditRowResponse>> courseGroups(
            @PathVariable UUID courseId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return ApiResponse.success(staffWorkflowService.getCourseGroups(courseId, principal, page, size));
    }

    @GetMapping("/courses/{courseId}/groups/{groupId}")
    public ApiResponse<GroupAuditDetailResponse> groupDetail(
            @PathVariable UUID courseId,
            @PathVariable UUID groupId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(staffGroupOversightService.getGroupDetail(courseId, groupId, principal));
    }

    @GetMapping("/courses/{courseId}/ungrouped-students")
    public ApiResponse<PageResponse<UngroupedStudentResponse>> ungroupedStudents(
            @PathVariable UUID courseId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return ApiResponse.success(staffGroupOversightService.getUngroupedStudents(courseId, principal, page, size));
    }

    @GetMapping("/courses/{courseId}/exports/topics")
    public ResponseEntity<byte[]> exportTopics(
            @PathVariable UUID courseId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return download(staffWorkflowService.exportTopics(courseId, principal));
    }

    @GetMapping("/courses/{courseId}/exports/groups")
    public ResponseEntity<byte[]> exportGroups(
            @PathVariable UUID courseId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return download(staffWorkflowService.exportGroups(courseId, principal));
    }

    @GetMapping("/courses/{courseId}/exports/roster")
    public ResponseEntity<byte[]> exportRoster(
            @PathVariable UUID courseId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return download(staffWorkflowService.exportRoster(courseId, principal));
    }

    private ResponseEntity<byte[]> download(ExportFileResponse export) {
        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(export.contentType()))
                .header(HttpHeaders.CONTENT_DISPOSITION, ContentDisposition.attachment()
                        .filename(export.filename(), StandardCharsets.UTF_8)
                        .build()
                        .toString())
                .body(export.content());
    }
}
