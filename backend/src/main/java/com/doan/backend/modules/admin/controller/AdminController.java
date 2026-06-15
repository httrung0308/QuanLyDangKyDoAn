package com.doan.backend.modules.admin.controller;

import com.doan.backend.common.dto.ApiResponse;
import com.doan.backend.common.dto.PageResponse;
import com.doan.backend.common.enums.Role;
import com.doan.backend.firebase.FirebaseAuthService;
import com.doan.backend.modules.admin.dto.request.CreateLecturerRequest;
import com.doan.backend.modules.admin.dto.request.StudentRosterImportRequest;
import com.doan.backend.modules.admin.dto.response.CreateLecturerResponse;
import com.doan.backend.modules.admin.dto.response.DashboardStatsResponse;
import com.doan.backend.modules.admin.dto.response.StudentListUploadResponse;
import com.doan.backend.modules.admin.dto.response.StudentRosterPreviewResponse;
import com.doan.backend.modules.admin.service.AdminLecturerService;
import com.doan.backend.modules.admin.service.AdminStatsService;
import com.doan.backend.modules.admin.service.AdminStudentListService;
import com.doan.backend.modules.user.dto.response.UserSummaryResponse;
import com.doan.backend.modules.user.service.UserService;
import com.doan.backend.security.FirebaseUserPrincipal;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.UUID;

@Tag(name = "Admin", description = "Admin-only operations")
@RestController
@RequestMapping("/api/v1/admin")
@RequiredArgsConstructor
@SecurityRequirement(name = "bearerAuth")
@PreAuthorize("hasRole('ADMIN')")
public class AdminController {

    private final FirebaseAuthService firebaseAuthService;
    private final AdminLecturerService adminLecturerService;
    private final AdminStatsService adminStatsService;
    private final AdminStudentListService adminStudentListService;
    private final UserService userService;

    @Operation(summary = "Create a lecturer account")
    @PostMapping("/lecturers")
    public ApiResponse<CreateLecturerResponse> createLecturer(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @Valid @RequestBody CreateLecturerRequest request) {
        return ApiResponse.success(adminLecturerService.createLecturer(request));
    }

    @Operation(summary = "Upload student list from Excel file")
    @PostMapping("/courses/{courseId}/upload-student-list")
    public ApiResponse<StudentListUploadResponse> uploadStudentList(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @PathVariable UUID courseId,
            @RequestParam("file") MultipartFile file,
            @RequestParam(defaultValue = "append") String mode) {
        return ApiResponse.success(adminStudentListService.uploadStudentList(courseId, file, mode));
    }

    @Operation(summary = "Preview student list from Excel file")
    @PostMapping("/student-list/preview")
    public ApiResponse<StudentRosterPreviewResponse> previewStudentList(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @RequestParam("file") MultipartFile file) {
        return ApiResponse.success(adminStudentListService.previewStudentList(file));
    }

    @Operation(summary = "Import reviewed student list rows")
    @PostMapping("/courses/{courseId}/student-list/import")
    public ApiResponse<StudentListUploadResponse> importStudentRows(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @PathVariable UUID courseId,
            @RequestParam(defaultValue = "append") String mode,
            @RequestBody StudentRosterImportRequest request) {
        return ApiResponse.success(adminStudentListService.importStudentRows(courseId, request, mode));
    }

    @Operation(summary = "Get dashboard statistics")
    @GetMapping("/dashboard/stats")
    public ApiResponse<DashboardStatsResponse> getDashboardStats(
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(adminStatsService.getDashboardStats());
    }

    @Operation(summary = "Disable a user account")
    @PatchMapping("/users/{uid}/disable")
    public ApiResponse<Void> disableUser(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @PathVariable String uid) {
        adminStudentListService.disableUser(uid);
        return ApiResponse.success(null, "User disabled");
    }

    @Operation(summary = "Enable a user account")
    @PatchMapping("/users/{uid}/enable")
    public ApiResponse<Void> enableUser(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @PathVariable String uid) {
        adminStudentListService.enableUser(uid);
        return ApiResponse.success(null, "User enabled");
    }

    @Operation(summary = "Search users by role and optional keyword")
    @GetMapping("/users")
    public ApiResponse<PageResponse<UserSummaryResponse>> searchUsers(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @RequestParam(required = false) Role role,
            @RequestParam(required = false) String search,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        PageRequest pageable = PageRequest.of(Math.max(page, 0), Math.min(Math.max(size, 1), 100));
        Page<UserSummaryResponse> result = userService.search(role, search, pageable);
        return ApiResponse.success(PageResponse.of(result));
    }
}
