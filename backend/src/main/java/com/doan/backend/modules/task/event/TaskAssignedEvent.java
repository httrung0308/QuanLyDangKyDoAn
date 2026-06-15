package com.doan.backend.modules.task.event;

import lombok.Getter;
import org.springframework.context.ApplicationEvent;

import java.util.Set;
import java.util.UUID;

@Getter
public class TaskAssignedEvent extends ApplicationEvent {

    private final UUID taskId;
    private final UUID groupId;
    private final String title;
    private final Set<String> assigneeIds;
    private final String assignedBy;

    public TaskAssignedEvent(Object source, UUID taskId, UUID groupId, String title,
                             Set<String> assigneeIds, String assignedBy) {
        super(source);
        this.taskId = taskId;
        this.groupId = groupId;
        this.title = title;
        this.assigneeIds = assigneeIds;
        this.assignedBy = assignedBy;
    }
}
