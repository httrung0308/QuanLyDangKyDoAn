package com.doan.backend.modules.notification.controller;

import com.doan.backend.common.dto.ApiResponse;
import com.doan.backend.common.dto.PageResponse;
import com.doan.backend.modules.notification.dto.response.NotificationResponse;
import com.doan.backend.modules.notification.service.NotificationService;
import com.doan.backend.security.FirebaseUserPrincipal;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;
import java.util.UUID;

@Tag(name = "Notification", description = "In-app notification feed")
@RestController
@RequestMapping("/api/v1/notifications")
@RequiredArgsConstructor
@SecurityRequirement(name = "bearerAuth")
public class NotificationController {

    private final NotificationService notificationService;

    @Operation(summary = "List my notifications (paginated)")
    @GetMapping("/me")
    public ApiResponse<PageResponse<NotificationResponse>> listMine(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @RequestParam(required = false) Boolean unread,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        Pageable pageable = PageRequest.of(Math.max(page, 0), Math.min(Math.max(size, 1), 100));
        return ApiResponse.success(notificationService.listMine(principal.getUid(), unread, pageable));
    }

    @Operation(summary = "Count my unread notifications")
    @GetMapping("/me/unread-count")
    public ApiResponse<Map<String, Long>> countUnread(
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        long count = notificationService.countUnread(principal.getUid());
        return ApiResponse.success(Map.of("count", count));
    }

    @Operation(summary = "Mark a notification as read")
    @PatchMapping("/{id}/read")
    public ApiResponse<NotificationResponse> markRead(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @PathVariable UUID id) {
        return ApiResponse.success(notificationService.markRead(id, principal.getUid()));
    }

    @Operation(summary = "Mark all my notifications as read")
    @PatchMapping("/read-all")
    public ApiResponse<Map<String, Integer>> markAllRead(
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        int updated = notificationService.markAllRead(principal.getUid());
        return ApiResponse.success(Map.of("updated", updated));
    }

    @Operation(summary = "Delete one of my notifications")
    @DeleteMapping("/{id}")
    public ApiResponse<Void> delete(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @PathVariable UUID id) {
        notificationService.delete(id, principal.getUid());
        return ApiResponse.success(null, "Deleted");
    }
}
