package com.doan.backend.modules.task.event;

import com.doan.backend.modules.task.entity.TaskEntity;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Component;

import java.util.HashSet;
import java.util.Set;

@Slf4j
@Component
@RequiredArgsConstructor
public class TaskEventPublisher {

    private final ApplicationEventPublisher eventPublisher;

    public void publishAssigned(TaskEntity task, Set<String> assignees, String assignedBy) {
        if (assignees == null || assignees.isEmpty()) {
            return;
        }
        eventPublisher.publishEvent(new TaskAssignedEvent(
                this, task.getId(), task.getGroupId(), task.getTitle(),
                new HashSet<>(assignees), assignedBy));
        log.debug("Published TaskAssignedEvent task={} recipients={}", task.getId(), assignees.size());
    }
}
