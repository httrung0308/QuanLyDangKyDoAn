package com.doan.backend.modules.task.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class TaskResponse {

    private UUID id;
    private UUID groupId;
    private String title;
    private String description;
    private String status;
    private String priority;
    private Instant dueDate;
    private String createdBy;
    private Set<String> assigneeIds;
    private Instant createdAt;
    private Instant updatedAt;
}
