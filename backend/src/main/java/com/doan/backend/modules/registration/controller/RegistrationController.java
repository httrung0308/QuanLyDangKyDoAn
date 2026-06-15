package com.doan.backend.modules.registration.controller;

import com.doan.backend.common.dto.ApiResponse;
import com.doan.backend.modules.registration.dto.request.CreateRegistrationRequest;
import com.doan.backend.modules.registration.dto.request.RejectRegistrationRequest;
import com.doan.backend.modules.registration.dto.response.RegistrationResponse;
import com.doan.backend.modules.registration.service.RegistrationService;
import com.doan.backend.security.FirebaseUserPrincipal;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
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
import java.util.UUID;

@Tag(name = "Registration", description = "Project topic registration management")
@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
public class RegistrationController {

    private final RegistrationService registrationService;

    @Operation(summary = "Register an approved topic immediately (leader only)")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/registrations")
    public ApiResponse<RegistrationResponse> submit(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @Valid @RequestBody CreateRegistrationRequest request) {
        return ApiResponse.success(registrationService.submit(request, principal),
                "Registration approved");
    }

    @Operation(summary = "List pending registrations for a course (lecturer only)")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/registrations")
    @PreAuthorize("hasAnyRole('LECTURER', 'ADMIN')")
    public ApiResponse<List<RegistrationResponse>> getPendingByCourse(
            @RequestParam UUID courseId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(registrationService.getPendingByCourse(courseId, principal));
    }

    @Operation(summary = "List registrations for a group")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/groups/{id}/registrations")
    public ApiResponse<List<RegistrationResponse>> getByGroup(
            @PathVariable("id") UUID groupId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(registrationService.getByGroup(groupId, principal));
    }

    @Operation(summary = "Approve a registration (lecturer of course)")
    @SecurityRequirement(name = "bearerAuth")
    @PatchMapping("/registrations/{id}/approve")
    @PreAuthorize("hasAnyRole('LECTURER', 'ADMIN')")
    public ApiResponse<RegistrationResponse> approve(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(registrationService.approve(id, principal),
                "Registration approved");
    }

    @Operation(summary = "Reject a registration with reason (lecturer of course)")
    @SecurityRequirement(name = "bearerAuth")
    @PatchMapping("/registrations/{id}/reject")
    @PreAuthorize("hasAnyRole('LECTURER', 'ADMIN')")
    public ApiResponse<RegistrationResponse> reject(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @Valid @RequestBody RejectRegistrationRequest request) {
        return ApiResponse.success(registrationService.reject(id, request, principal),
                "Registration rejected");
    }

    @Operation(summary = "Cancel a pending registration (leader or admin)")
    @SecurityRequirement(name = "bearerAuth")
    @PatchMapping("/registrations/{id}/cancel")
    public ApiResponse<RegistrationResponse> cancel(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(registrationService.cancel(id, principal),
                "Registration cancelled");
    }
}
