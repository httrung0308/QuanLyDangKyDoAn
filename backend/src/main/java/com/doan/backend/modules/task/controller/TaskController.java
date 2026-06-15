package com.doan.backend.modules.task.controller;

import com.doan.backend.common.dto.ApiResponse;
import com.doan.backend.modules.task.dto.request.CreateTaskRequest;
import com.doan.backend.modules.task.dto.request.UpdateTaskRequest;
import com.doan.backend.modules.task.dto.request.UpdateTaskStatusRequest;
import com.doan.backend.modules.task.dto.response.TaskResponse;
import com.doan.backend.modules.task.service.TaskService;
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

@Tag(name = "Task", description = "Group task management")
@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
public class TaskController {

    private final TaskService taskService;

    @Operation(summary = "Create a task in a group (leader only)")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/groups/{id}/tasks")
    public ApiResponse<TaskResponse> create(
            @PathVariable("id") UUID groupId,
            @Valid @RequestBody CreateTaskRequest request,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(taskService.createTask(groupId, request, principal),
                "Task created");
    }

    @Operation(summary = "List tasks of a group (member only)")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/groups/{id}/tasks")
    public ApiResponse<List<TaskResponse>> list(
            @PathVariable("id") UUID groupId,
            @RequestParam(required = false) String status,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(taskService.listByGroup(groupId, status, principal));
    }

    @Operation(summary = "Update a task (leader only)")
    @SecurityRequirement(name = "bearerAuth")
    @PatchMapping("/tasks/{id}")
    public ApiResponse<TaskResponse> update(
            @PathVariable UUID id,
            @Valid @RequestBody UpdateTaskRequest request,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(taskService.updateTask(id, request, principal),
                "Task updated");
    }

    @Operation(summary = "Update task status (leader or assignee)")
    @SecurityRequirement(name = "bearerAuth")
    @PatchMapping("/tasks/{id}/status")
    public ApiResponse<TaskResponse> updateStatus(
            @PathVariable UUID id,
            @Valid @RequestBody UpdateTaskStatusRequest request,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(taskService.updateStatus(id, request, principal),
                "Task status updated");
    }

    @Operation(summary = "Delete a task (leader only)")
    @SecurityRequirement(name = "bearerAuth")
    @DeleteMapping("/tasks/{id}")
    public ApiResponse<Void> delete(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        taskService.deleteTask(id, principal);
        return ApiResponse.success(null, "Task deleted");
    }
}
