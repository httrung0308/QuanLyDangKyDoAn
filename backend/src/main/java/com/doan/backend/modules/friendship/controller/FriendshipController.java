package com.doan.backend.modules.friendship.controller;

import com.doan.backend.common.dto.ApiResponse;
import com.doan.backend.modules.friendship.dto.request.SendFriendRequest;
import com.doan.backend.modules.friendship.dto.response.FriendshipResponse;
import com.doan.backend.modules.friendship.service.FriendshipService;
import com.doan.backend.security.FirebaseUserPrincipal;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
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

import java.util.List;
import java.util.UUID;

@Tag(name = "Friendship", description = "Friendship management (send / accept / reject / unfriend)")
@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
public class FriendshipController {

    private final FriendshipService friendshipService;

    @Operation(summary = "Send a friend request")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/friendships")
    public ApiResponse<FriendshipResponse> send(
            @Valid @RequestBody SendFriendRequest request,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(friendshipService.sendRequest(request, principal),
                "Friend request sent");
    }

    @Operation(summary = "List friendships of the current user (optional status filter)")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/friendships")
    public ApiResponse<List<FriendshipResponse>> list(
            @RequestParam(required = false) String status,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(friendshipService.list(status, principal));
    }

    @Operation(summary = "List pending friend requests received by the current user")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/friendships/pending")
    public ApiResponse<List<FriendshipResponse>> listPending(
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(friendshipService.listPendingReceived(principal));
    }

    @Operation(summary = "List pending friend requests sent by the current user")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/friendships/sent")
    public ApiResponse<List<FriendshipResponse>> listSent(
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(friendshipService.listPendingSent(principal));
    }

    @Operation(summary = "Accept a pending friend request (receiver only)")
    @SecurityRequirement(name = "bearerAuth")
    @PatchMapping("/friendships/{id}/accept")
    public ApiResponse<FriendshipResponse> accept(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(friendshipService.accept(id, principal), "Friendship accepted");
    }

    @Operation(summary = "Reject a pending friend request (receiver only)")
    @SecurityRequirement(name = "bearerAuth")
    @PatchMapping("/friendships/{id}/reject")
    public ApiResponse<FriendshipResponse> reject(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(friendshipService.reject(id, principal), "Friendship rejected");
    }

    @Operation(summary = "Remove a friendship (either party)")
    @SecurityRequirement(name = "bearerAuth")
    @DeleteMapping("/friendships/{id}")
    public ApiResponse<Void> unfriend(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        friendshipService.unfriend(id, principal);
        return ApiResponse.success(null, "Friendship removed");
    }
}
