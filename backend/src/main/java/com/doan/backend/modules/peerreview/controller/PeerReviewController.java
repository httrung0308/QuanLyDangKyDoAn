package com.doan.backend.modules.peerreview.controller;

import com.doan.backend.common.dto.ApiResponse;
import com.doan.backend.modules.peerreview.dto.request.BatchPeerReviewRequest;
import com.doan.backend.modules.peerreview.dto.request.CreatePeerReviewRequest;
import com.doan.backend.modules.peerreview.dto.response.PeerReviewResponse;
import com.doan.backend.modules.peerreview.service.PeerReviewService;
import com.doan.backend.security.FirebaseUserPrincipal;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@Tag(name = "PeerReview", description = "Peer review between group members")
@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
public class PeerReviewController {

    private final PeerReviewService peerReviewService;

    @Operation(summary = "Submit a peer review for a teammate")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/peer-reviews")
    public ApiResponse<PeerReviewResponse> submit(
            @Valid @RequestBody CreatePeerReviewRequest request,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(peerReviewService.submit(request, principal),
                "Peer review submitted");
    }

    @Operation(summary = "Submit peer reviews for multiple teammates transactionally")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/peer-reviews/batch")
    public ApiResponse<List<PeerReviewResponse>> submitBatch(
            @Valid @RequestBody BatchPeerReviewRequest request,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(peerReviewService.submitBatch(request, principal),
                "Peer reviews submitted");
    }

    @Operation(summary = "List peer reviews in a group (lecturer: full, student: own received with anonymous mask)")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/groups/{id}/peer-reviews")
    public ApiResponse<List<PeerReviewResponse>> listByGroup(
            @PathVariable("id") UUID groupId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(peerReviewService.listByGroup(groupId, principal));
    }

    @Operation(summary = "Check whether current user submitted peer reviews for a group")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/groups/{id}/peer-reviews/submitted")
    public ApiResponse<Boolean> hasSubmitted(
            @PathVariable("id") UUID groupId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(peerReviewService.hasSubmitted(groupId, principal));
    }

    @Operation(summary = "List peer reviews submitted by the current user for a group")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/groups/{id}/peer-reviews/submitted/me")
    public ApiResponse<List<PeerReviewResponse>> listSubmitted(
            @PathVariable("id") UUID groupId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(peerReviewService.listSubmitted(groupId, principal));
    }

    @Operation(summary = "List peer reviews received by the current user")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/users/me/peer-reviews/received")
    public ApiResponse<Page<PeerReviewResponse>> listReceived(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        Pageable pageable = PageRequest.of(Math.max(page, 0), Math.min(Math.max(size, 1), 100));
        return ApiResponse.success(peerReviewService.listReceived(principal, pageable));
    }
}
