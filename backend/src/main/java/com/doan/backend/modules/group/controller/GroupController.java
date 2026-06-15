package com.doan.backend.modules.group.controller;

import com.doan.backend.common.dto.ApiResponse;
import com.doan.backend.modules.group.dto.request.CreateGroupRequest;
import com.doan.backend.modules.group.dto.request.JoinByCodeRequest;
import com.doan.backend.modules.group.dto.request.TransferLeaderRequest;
import com.doan.backend.modules.group.dto.request.UpdateGroupRequest;
import com.doan.backend.modules.group.dto.response.GroupResponse;
import com.doan.backend.modules.group.dto.response.GroupSummaryResponse;
import com.doan.backend.modules.group.service.GroupService;
import com.doan.backend.security.FirebaseUserPrincipal;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@Tag(name = "Group", description = "Group lifecycle management")
@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
public class GroupController {

    private final GroupService groupService;

    @Operation(summary = "Create a new group (current user becomes leader)")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/groups")
    public ApiResponse<GroupResponse> createGroup(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @Valid @RequestBody CreateGroupRequest request) {
        return ApiResponse.success(groupService.createGroup(request, principal),
                "Group created");
    }

    @Operation(summary = "Get group detail with member list")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/groups/{id}")
    public ApiResponse<GroupResponse> getGroup(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(groupService.getGroup(id, principal));
    }

    @Operation(summary = "List all groups the current user belongs to")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/users/me/groups")
    public ApiResponse<List<GroupSummaryResponse>> getMyGroups(
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(groupService.getMyGroups(principal));
    }

    @Operation(summary = "List groups in a course visible to the current user")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/courses/{courseId}/groups")
    public ApiResponse<List<GroupSummaryResponse>> getCourseGroups(
            @PathVariable UUID courseId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(groupService.getGroupsByCourse(courseId, principal));
    }

    @Operation(summary = "List open groups in a course")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/courses/{courseId}/groups/open")
    public ApiResponse<List<GroupSummaryResponse>> getOpenCourseGroups(
            @PathVariable UUID courseId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(groupService.getOpenGroupsByCourse(courseId, principal));
    }

    @Operation(summary = "Preview a group by invite code without joining")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/groups/invite/{inviteCode}/preview")
    public ApiResponse<GroupResponse> previewByInviteCode(
            @PathVariable String inviteCode,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(groupService.previewByInviteCode(inviteCode, principal));
    }

    @Operation(summary = "Update group profile (leader only)")
    @SecurityRequirement(name = "bearerAuth")
    @PatchMapping("/groups/{id}")
    public ApiResponse<GroupResponse> updateGroup(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @Valid @RequestBody UpdateGroupRequest request) {
        return ApiResponse.success(groupService.updateGroup(id, request, principal),
                "Group updated");
    }

    @Operation(summary = "Join a group by invite code")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/groups/join")
    public ApiResponse<GroupResponse> joinByCode(
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @Valid @RequestBody JoinByCodeRequest request) {
        return ApiResponse.success(groupService.joinByCode(request, principal),
                "Joined group");
    }

    @Operation(summary = "Kick a member from the group (leader only)")
    @SecurityRequirement(name = "bearerAuth")
    @DeleteMapping("/groups/{id}/members/{userId}")
    public ApiResponse<Void> kickMember(
            @PathVariable UUID id,
            @PathVariable String userId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        groupService.kickMember(id, userId, principal);
        return ApiResponse.success(null, "Member kicked");
    }

    @Operation(summary = "Leave a group (member only, leader cannot leave)")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/groups/{id}/leave")
    public ApiResponse<Void> leaveGroup(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        groupService.leaveGroup(id, principal);
        return ApiResponse.success(null, "Left group");
    }

    @Operation(summary = "Transfer group leadership to another member")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/groups/{id}/transfer-leader")
    public ApiResponse<GroupResponse> transferLeader(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal,
            @Valid @RequestBody TransferLeaderRequest request) {
        return ApiResponse.success(groupService.transferLeader(id, request, principal),
                "Leadership transferred");
    }

    @Operation(summary = "Delete a group (leader only, refuses if active registration exists)")
    @SecurityRequirement(name = "bearerAuth")
    @DeleteMapping("/groups/{id}")
    public ApiResponse<Void> deleteGroup(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        groupService.deleteGroup(id, principal);
        return ApiResponse.success(null, "Group deleted");
    }
}
