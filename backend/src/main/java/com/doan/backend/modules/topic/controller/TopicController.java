package com.doan.backend.modules.topic.controller;

import com.doan.backend.common.dto.ApiResponse;
import com.doan.backend.common.dto.PageResponse;
import com.doan.backend.modules.course.service.CourseService;
import com.doan.backend.modules.topic.dto.request.CreateTopicRequest;
import com.doan.backend.modules.topic.dto.request.CreateTopicAttachmentRequest;
import com.doan.backend.modules.topic.dto.request.RejectTopicRequest;
import com.doan.backend.modules.topic.dto.request.TopicImportRowsRequest;
import com.doan.backend.modules.topic.dto.request.UpdateTopicRequest;
import com.doan.backend.modules.topic.dto.response.TopicAttachmentResponse;
import com.doan.backend.modules.topic.dto.response.TopicImportPreviewResponse;
import com.doan.backend.modules.topic.dto.response.TopicImportResponse;
import com.doan.backend.modules.topic.dto.response.TopicResponse;
import com.doan.backend.modules.topic.dto.response.TopicSummaryResponse;
import com.doan.backend.modules.topic.service.TopicAttachmentService;
import com.doan.backend.modules.topic.service.TopicExcelUploadService;
import com.doan.backend.modules.topic.service.TopicService;
import com.doan.backend.security.FirebaseUserPrincipal;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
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
import org.springframework.web.multipart.MultipartFile;

import java.util.UUID;

@Tag(name = "Topic", description = "Project topics within a course (incl. student-proposed custom topics)")
@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
public class TopicController {

    private final TopicService topicService;
    private final TopicAttachmentService topicAttachmentService;
    private final TopicExcelUploadService topicExcelUploadService;
    private final CourseService courseService;

    @Operation(summary = "List topics in a course (optionally filter by status)")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/courses/{courseId}/topics")
    public ApiResponse<PageResponse<TopicSummaryResponse>> listByCourse(
            @PathVariable UUID courseId,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) Boolean isCustom,
            @RequestParam(required = false) Boolean hasCapacity,
            @RequestParam(required = false) String proposer,
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @PageableDefault(size = 20) Pageable pageable) {
        return ApiResponse.success(PageResponse.of(
                topicService.listByCourse(courseId, status, isCustom, hasCapacity, proposer, principal, pageable)));
    }

    @Operation(summary = "Get topic detail")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/topics/{id}")
    public ApiResponse<TopicResponse> get(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(topicService.get(id, principal));
    }

    @Operation(summary = "Create a topic in a course (lecturer/admin: approved; student: pending custom)")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/courses/{courseId}/topics")
    @PreAuthorize("hasAnyRole('STUDENT', 'LECTURER', 'ADMIN')")
    public ResponseEntity<ApiResponse<TopicResponse>> create(
            @PathVariable UUID courseId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @Valid @RequestBody CreateTopicRequest request) {
        TopicResponse created = topicService.create(courseId, request, principal);
        return ResponseEntity.status(201).body(ApiResponse.success(created, "Topic created"));
    }

    @Operation(summary = "Download Excel template for topic import")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/courses/{courseId}/topics/upload-template")
    @PreAuthorize("hasAnyRole('LECTURER', 'ADMIN')")
    public ResponseEntity<byte[]> downloadUploadTemplate(@PathVariable UUID courseId) {
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=topic-upload-template.xlsx")
                .contentType(MediaType.parseMediaType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"))
                .body(topicExcelUploadService.buildTemplate());
    }

    @Operation(summary = "Upload topics from Excel file")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/courses/{courseId}/topics/upload")
    @PreAuthorize("hasAnyRole('LECTURER', 'ADMIN')")
    public ApiResponse<TopicImportResponse> uploadTopics(
            @PathVariable UUID courseId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @RequestParam("file") MultipartFile file) {
        return ApiResponse.success(topicExcelUploadService.upload(courseId, file, principal));
    }

    @Operation(summary = "Preview topics from Excel file")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/courses/{courseId}/topics/preview-upload")
    @PreAuthorize("hasAnyRole('LECTURER', 'ADMIN')")
    public ApiResponse<TopicImportPreviewResponse> previewTopics(
            @PathVariable UUID courseId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @RequestParam("file") MultipartFile file) {
        courseService.get(courseId, principal);
        return ApiResponse.success(topicExcelUploadService.preview(file));
    }

    @Operation(summary = "Import reviewed topic rows")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/courses/{courseId}/topics/import-rows")
    @PreAuthorize("hasAnyRole('LECTURER', 'ADMIN')")
    public ApiResponse<TopicImportResponse> importTopicRows(
            @PathVariable UUID courseId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @RequestBody TopicImportRowsRequest request) {
        return ApiResponse.success(topicExcelUploadService.importRows(courseId, request, principal));
    }

    @Operation(summary = "Update topic (owning lecturer or admin)")
    @SecurityRequirement(name = "bearerAuth")
    @PatchMapping("/topics/{id}")
    @PreAuthorize("hasAnyRole('LECTURER', 'ADMIN')")
    public ApiResponse<TopicResponse> update(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @Valid @RequestBody UpdateTopicRequest request) {
        return ApiResponse.success(topicService.update(id, request, principal));
    }

    @Operation(summary = "Approve a pending custom topic (owning lecturer or admin)")
    @SecurityRequirement(name = "bearerAuth")
    @PatchMapping("/topics/{id}/approve")
    @PreAuthorize("hasAnyRole('LECTURER', 'ADMIN')")
    public ApiResponse<TopicResponse> approve(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(topicService.approve(id, principal), "Topic approved");
    }

    @Operation(summary = "Reject a pending custom topic with reason")
    @SecurityRequirement(name = "bearerAuth")
    @PatchMapping("/topics/{id}/reject")
    @PreAuthorize("hasAnyRole('LECTURER', 'ADMIN')")
    public ApiResponse<TopicResponse> reject(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @Valid @RequestBody RejectTopicRequest request) {
        return ApiResponse.success(topicService.reject(id, request.getReason(), principal),
                "Topic rejected");
    }

    @Operation(summary = "Delete topic (owning lecturer or admin; notifies registered groups when reason is supplied)")
    @SecurityRequirement(name = "bearerAuth")
    @DeleteMapping("/topics/{id}")
    @PreAuthorize("hasAnyRole('LECTURER', 'ADMIN')")
    public ApiResponse<Void> delete(
            @PathVariable UUID id,
            @RequestParam(required = false) String reason,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        topicService.delete(id, reason, principal);
        return ApiResponse.success(null, "Topic deleted");
    }

    @Operation(summary = "Add topic attachment metadata (owning lecturer/admin)")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/topics/{id}/attachments/metadata")
    @PreAuthorize("hasAnyRole('LECTURER', 'ADMIN')")
    public ApiResponse<TopicAttachmentResponse> addAttachment(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @Valid @RequestBody CreateTopicAttachmentRequest request) {
        return ApiResponse.success(topicAttachmentService.create(id, request, principal),
                "Topic attachment created");
    }

    @Operation(summary = "Delete topic attachment metadata (owning lecturer/admin)")
    @SecurityRequirement(name = "bearerAuth")
    @DeleteMapping("/topic-attachments/{id}")
    @PreAuthorize("hasAnyRole('LECTURER', 'ADMIN')")
    public ApiResponse<Void> deleteAttachment(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        topicAttachmentService.delete(id, principal);
        return ApiResponse.success(null, "Topic attachment deleted");
    }
}
