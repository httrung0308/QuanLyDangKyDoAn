package com.doan.backend.modules.user.controller;

import com.doan.backend.common.dto.ApiResponse;
import com.doan.backend.common.dto.PageResponse;
import com.doan.backend.common.enums.Role;
import com.doan.backend.firebase.FirebaseAuthService;
import com.doan.backend.modules.user.dto.request.RegisterUserRequest;
import com.doan.backend.modules.user.dto.request.UpdateFcmTokenRequest;
import com.doan.backend.modules.user.dto.request.UpdateUserRequest;
import com.doan.backend.modules.user.dto.response.UserResponse;
import com.doan.backend.modules.user.dto.response.UserSummaryResponse;
import com.doan.backend.modules.user.service.UserService;
import com.doan.backend.security.FirebaseUserPrincipal;
import com.google.firebase.auth.FirebaseToken;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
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

import java.util.List;
import java.util.Map;

@Tag(name = "User", description = "User profile and self-registration")
@RestController
@RequestMapping("/api/v1/users")
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;
    private final FirebaseAuthService firebaseAuthService;

    @Operation(summary = "Self-register student profile after Firebase Auth signup (public)")
    @PostMapping("/register")
    public ApiResponse<UserResponse> register(@Valid @RequestBody RegisterUserRequest request) {
        // Public endpoint — verify Firebase token server-side
        FirebaseToken decoded = firebaseAuthService.verifyIdToken(request.getIdToken());
        UserResponse response = userService.registerStudent(
                decoded.getUid(), decoded.getEmail(), request);
        return ApiResponse.success(response, "Registered; refresh your ID token to pick up the role claim.");
    }

    @Operation(summary = "Get current user profile")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/me")
    public ApiResponse<UserResponse> me(@AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(userService.getByUid(principal.getUid()));
    }

    @Operation(summary = "Update current user profile (partial)")
    @SecurityRequirement(name = "bearerAuth")
    @PatchMapping("/me")
    public ApiResponse<UserResponse> updateMe(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @Valid @RequestBody UpdateUserRequest request) {
        return ApiResponse.success(userService.updateMe(principal.getUid(), request));
    }

    @Operation(summary = "Mark first-login password change complete after Firebase password update")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/me/password-changed")
    public ApiResponse<UserResponse> markPasswordChanged(
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(userService.markPasswordChanged(principal.getUid()));
    }

    @Operation(summary = "Register/rotate this device's FCM token")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/me/fcm-token")
    public ApiResponse<Void> updateFcmToken(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @Valid @RequestBody UpdateFcmTokenRequest request) {
        userService.updateFcmToken(principal.getUid(), request.getFcmToken());
        return ApiResponse.success(null);
    }

    @Operation(summary = "Search active users for friendship discovery")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/search")
    public ApiResponse<PageResponse<UserSummaryResponse>> search(
            @RequestParam(name = "q", required = false) String query,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        PageRequest pageable = PageRequest.of(Math.max(page, 0), Math.min(Math.max(size, 1), 50));
        return ApiResponse.success(PageResponse.of(
                userService.searchActiveUsers(query, principal.getUid(), pageable)));
    }

    @Operation(summary = "Get lightweight user summaries by id")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/summaries")
    public ApiResponse<Map<String, UserSummaryResponse>> summaries(
            @RequestParam List<String> ids) {
        return ApiResponse.success(userService.getUserSummaries(ids));
    }

    @Operation(summary = "List users (admin/lecturer only)")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'LECTURER')")
    public ApiResponse<PageResponse<UserSummaryResponse>> list(
            @RequestParam(required = false) Role role,
            @PageableDefault(size = 20) Pageable pageable) {
        return ApiResponse.success(PageResponse.of(userService.list(role, pageable)));
    }

    @Operation(summary = "Get a user by id (admin/lecturer only)")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'LECTURER')")
    public ApiResponse<UserResponse> getById(@PathVariable String id) {
        return ApiResponse.success(userService.getByUid(id));
    }
}
