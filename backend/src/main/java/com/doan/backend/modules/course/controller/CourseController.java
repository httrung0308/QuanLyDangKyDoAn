package com.doan.backend.modules.course.controller;

import com.doan.backend.common.dto.ApiResponse;
import com.doan.backend.common.dto.PageResponse;
import com.doan.backend.modules.course.dto.request.CreateCourseRequest;
import com.doan.backend.modules.course.dto.request.EnrollStudentsRequest;
import com.doan.backend.modules.course.dto.request.UpdateCourseRequest;
import com.doan.backend.modules.course.dto.response.CourseResponse;
import com.doan.backend.modules.course.dto.response.CourseSummaryResponse;
import com.doan.backend.modules.course.service.CourseService;
import com.doan.backend.modules.user.dto.response.UserResponse;
import com.doan.backend.security.FirebaseUserPrincipal;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;
import java.util.List;

@Tag(name = "Course", description = "Course catalog (semester, lecturers, enrolled classes)")
@RestController
@RequestMapping("/api/v1/courses")
@RequiredArgsConstructor
public class CourseController {

    private final CourseService courseService;

    @Operation(summary = "List courses (filtered per role: student → enrolled, lecturer → owned, admin → all)")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping
    public ApiResponse<PageResponse<CourseSummaryResponse>> list(
            @RequestParam(required = false) String semester,
            @RequestParam(required = false) String academicYear,
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @PageableDefault(size = 20) Pageable pageable) {
        return ApiResponse.success(PageResponse.of(
                courseService.list(semester, academicYear, pageable, principal)));
    }

    @Operation(summary = "Get course detail")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/{id}")
    public ApiResponse<CourseResponse> get(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(courseService.get(id, principal));
    }

    @Operation(summary = "Create course (admin only)")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<CourseResponse>> create(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @Valid @RequestBody CreateCourseRequest request) {
        CourseResponse created = courseService.create(request, principal);
        return ResponseEntity.status(201).body(ApiResponse.success(created, "Course created"));
    }

    @Operation(summary = "Update course (admin or lecturers of this course)")
    @SecurityRequirement(name = "bearerAuth")
    @PatchMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'LECTURER')")
    public ApiResponse<CourseResponse> update(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @Valid @RequestBody UpdateCourseRequest request) {
        return ApiResponse.success(courseService.update(id, request, principal));
    }

    @Operation(summary = "Delete course (admin only)")
    @SecurityRequirement(name = "bearerAuth")
    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<Void> delete(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        courseService.delete(id, principal);
        return ApiResponse.success(null, "Course deleted");
    }

    @Operation(summary = "Add or replace the list of student MSSV enrolled in this course (admin or course lecturer)")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/{id}/enroll-students")
    @PreAuthorize("hasAnyRole('ADMIN', 'LECTURER')")
    public ApiResponse<Void> enrollStudents(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @Valid @RequestBody EnrollStudentsRequest request,
            @RequestParam(defaultValue = "append") String mode) {
        courseService.enrollStudents(id, request.getMssvList(), principal, mode);
        return ApiResponse.success(null, "Enrolled students updated");
    }

    @Operation(summary = "List students enrolled in this course (admin or course lecturer)")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/{id}/students")
    @PreAuthorize("hasAnyRole('ADMIN', 'LECTURER')")
    public ApiResponse<List<UserResponse>> enrolledStudents(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(courseService.getEnrolledStudents(id, principal));
    }
}
