package com.doan.backend.modules.task.service;

import com.doan.backend.modules.task.dto.request.CreateTaskRequest;
import com.doan.backend.modules.task.dto.request.UpdateTaskRequest;
import com.doan.backend.modules.task.dto.request.UpdateTaskStatusRequest;
import com.doan.backend.modules.task.dto.response.TaskResponse;
import com.doan.backend.security.FirebaseUserPrincipal;

import java.util.List;
import java.util.UUID;

public interface TaskService {

    TaskResponse createTask(UUID groupId, CreateTaskRequest request, FirebaseUserPrincipal principal);

    List<TaskResponse> listByGroup(UUID groupId, String status, FirebaseUserPrincipal principal);

    TaskResponse updateTask(UUID taskId, UpdateTaskRequest request, FirebaseUserPrincipal principal);

    TaskResponse updateStatus(UUID taskId, UpdateTaskStatusRequest request, FirebaseUserPrincipal principal);

    void deleteTask(UUID taskId, FirebaseUserPrincipal principal);
}
