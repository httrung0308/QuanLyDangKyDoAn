package com.doan.backend.modules.task.service.impl;

import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.group.entity.GroupEntity;
import com.doan.backend.modules.group.repository.GroupMemberRepository;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.modules.task.dto.request.CreateTaskRequest;
import com.doan.backend.modules.task.dto.request.UpdateTaskRequest;
import com.doan.backend.modules.task.dto.request.UpdateTaskStatusRequest;
import com.doan.backend.modules.task.dto.response.TaskResponse;
import com.doan.backend.modules.task.entity.TaskEntity;
import com.doan.backend.modules.task.entity.TaskPriority;
import com.doan.backend.modules.task.entity.TaskStatus;
import com.doan.backend.modules.task.event.TaskEventPublisher;
import com.doan.backend.modules.task.mapper.TaskMapper;
import com.doan.backend.modules.task.repository.TaskRepository;
import com.doan.backend.modules.task.service.TaskService;
import com.doan.backend.security.FirebaseUserPrincipal;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class TaskServiceImpl implements TaskService {

    private final TaskRepository taskRepository;
    private final TaskMapper taskMapper;
    private final GroupRepository groupRepository;
    private final GroupMemberRepository groupMemberRepository;
    private final TaskEventPublisher eventPublisher;

    @Override
    @Transactional
    public TaskResponse createTask(UUID groupId, CreateTaskRequest request, FirebaseUserPrincipal principal) {
        GroupEntity group = requireGroup(groupId);
        requireLeader(group, principal);

        Set<String> assignees = request.getAssigneeIds() == null
                ? new HashSet<>()
                : new HashSet<>(request.getAssigneeIds());
        validateAssigneesAreMembers(groupId, assignees);

        String priority = StringUtils.hasText(request.getPriority())
                ? normalizePriority(request.getPriority())
                : TaskPriority.MEDIUM;

        TaskEntity entity = TaskEntity.builder()
                .id(UUID.randomUUID())
                .groupId(groupId)
                .title(request.getTitle())
                .description(request.getDescription())
                .status(TaskStatus.TODO)
                .priority(priority)
                .dueDate(request.getDueDate())
                .createdBy(principal.getUid())
                .assigneeIds(assignees)
                .build();

        TaskEntity saved = taskRepository.save(entity);
        eventPublisher.publishAssigned(saved, assignees, principal.getUid());
        log.info("Task {} created in group {} by {}", saved.getId(), groupId, principal.getUid());
        return taskMapper.toResponse(saved);
    }

    @Override
    @Transactional(readOnly = true)
    public List<TaskResponse> listByGroup(UUID groupId, String status, FirebaseUserPrincipal principal) {
        requireGroup(groupId);
        requireMember(groupId, principal.getUid());

        List<TaskEntity> entities = StringUtils.hasText(status)
                ? taskRepository.findByGroupIdAndStatus(groupId, normalizeStatus(status))
                : taskRepository.findByGroupId(groupId);

        return entities.stream().map(taskMapper::toResponse).toList();
    }

    @Override
    @Transactional
    public TaskResponse updateTask(UUID taskId, UpdateTaskRequest request, FirebaseUserPrincipal principal) {
        TaskEntity task = requireTask(taskId);
        GroupEntity group = requireGroup(task.getGroupId());
        requireLeader(group, principal);

        if (StringUtils.hasText(request.getTitle())) {
            task.setTitle(request.getTitle());
        }
        if (request.getDescription() != null) {
            task.setDescription(request.getDescription());
        }
        if (StringUtils.hasText(request.getPriority())) {
            task.setPriority(normalizePriority(request.getPriority()));
        }
        if (request.getDueDate() != null) {
            task.setDueDate(request.getDueDate());
        }
        if (request.getAssigneeIds() != null) {
            Set<String> assignees = new HashSet<>(request.getAssigneeIds());
            validateAssigneesAreMembers(task.getGroupId(), assignees);
            task.setAssigneeIds(assignees);
        }

        TaskEntity saved = taskRepository.save(task);
        if (request.getAssigneeIds() != null) {
            eventPublisher.publishAssigned(saved, saved.getAssigneeIds(), principal.getUid());
        }
        return taskMapper.toResponse(saved);
    }

    @Override
    @Transactional
    public TaskResponse updateStatus(UUID taskId, UpdateTaskStatusRequest request, FirebaseUserPrincipal principal) {
        TaskEntity task = requireTask(taskId);
        GroupEntity group = requireGroup(task.getGroupId());

        boolean isLeader = group.getLeaderId().equals(principal.getUid());
        boolean isAssignee = task.getAssigneeIds() != null && task.getAssigneeIds().contains(principal.getUid());
        if (!isLeader && !isAssignee) {
            throw new AppException(ErrorCode.TASK_NOT_ASSIGNEE);
        }

        task.setStatus(normalizeStatus(request.getStatus()));
        TaskEntity saved = taskRepository.save(task);
        return taskMapper.toResponse(saved);
    }

    @Override
    @Transactional
    public void deleteTask(UUID taskId, FirebaseUserPrincipal principal) {
        TaskEntity task = requireTask(taskId);
        GroupEntity group = requireGroup(task.getGroupId());
        requireLeader(group, principal);
        taskRepository.delete(task);
        log.info("Task {} deleted by {}", taskId, principal.getUid());
    }

    // ----- helpers -----

    private TaskEntity requireTask(UUID taskId) {
        return taskRepository.findById(taskId)
                .orElseThrow(() -> new AppException(ErrorCode.TASK_NOT_FOUND));
    }

    private GroupEntity requireGroup(UUID groupId) {
        return groupRepository.findById(groupId)
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));
    }

    private void requireLeader(GroupEntity group, FirebaseUserPrincipal principal) {
        if (!group.getLeaderId().equals(principal.getUid())) {
            throw new AppException(ErrorCode.NOT_GROUP_LEADER);
        }
    }

    private void requireMember(UUID groupId, String userId) {
        if (!groupMemberRepository.existsByGroupIdAndUserId(groupId, userId)) {
            throw new AppException(ErrorCode.NOT_GROUP_MEMBER);
        }
    }

    private void validateAssigneesAreMembers(UUID groupId, Set<String> assigneeIds) {
        if (assigneeIds.isEmpty()) {
            return;
        }
        List<String> validMemberIds = groupMemberRepository.findUserIdsInGroup(groupId, new ArrayList<>(assigneeIds));
        Set<String> validSet = new HashSet<>(validMemberIds);
        for (String uid : assigneeIds) {
            if (!validSet.contains(uid)) {
                throw new AppException(ErrorCode.TASK_ASSIGNEE_NOT_MEMBER,
                        "User " + uid + " is not a member of group " + groupId);
            }
        }
    }

    private String normalizeStatus(String raw) {
        String value = raw == null ? "" : raw.trim().toLowerCase();
        if (!TaskStatus.ALL.contains(value)) {
            throw new AppException(ErrorCode.TASK_INVALID_STATUS, "Invalid task status: " + raw);
        }
        return value;
    }

    private String normalizePriority(String raw) {
        String value = raw == null ? "" : raw.trim().toLowerCase();
        if (!TaskPriority.ALL.contains(value)) {
            throw new AppException(ErrorCode.TASK_INVALID_PRIORITY, "Invalid task priority: " + raw);
        }
        return value;
    }
}
