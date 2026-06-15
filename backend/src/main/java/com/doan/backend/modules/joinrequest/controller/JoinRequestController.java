package com.doan.backend.modules.joinrequest.controller;

import com.doan.backend.common.dto.ApiResponse;
import com.doan.backend.modules.joinrequest.dto.response.JoinRequestResponse;
import com.doan.backend.modules.joinrequest.service.JoinRequestService;
import com.doan.backend.security.FirebaseUserPrincipal;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@Tag(name = "JoinRequest", description = "Group join request management")
@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
public class JoinRequestController {

    private final JoinRequestService joinRequestService;

    @Operation(summary = "Request to join a group")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/groups/{id}/join-requests")
    public ApiResponse<JoinRequestResponse> request(
            @PathVariable("id") UUID groupId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(joinRequestService.request(groupId, principal),
                "Join request submitted");
    }

    @Operation(summary = "List pending join requests for a group (leader only)")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/groups/{id}/join-requests")
    public ApiResponse<List<JoinRequestResponse>> getPendingRequests(
            @PathVariable("id") UUID groupId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(joinRequestService.getPendingRequests(groupId, principal));
    }

    @Operation(summary = "Approve a join request (leader only)")
    @SecurityRequirement(name = "bearerAuth")
    @PatchMapping("/join-requests/{id}/approve")
    public ApiResponse<JoinRequestResponse> approve(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(joinRequestService.approve(id, principal),
                "Join request approved");
    }

    @Operation(summary = "Reject a join request (leader only)")
    @SecurityRequirement(name = "bearerAuth")
    @PatchMapping("/join-requests/{id}/reject")
    public ApiResponse<JoinRequestResponse> reject(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(joinRequestService.reject(id, principal),
                "Join request rejected");
    }
}
