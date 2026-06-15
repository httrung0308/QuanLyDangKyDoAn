package com.doan.backend.modules.task;

import com.doan.backend.modules.group.entity.GroupEntity;
import com.doan.backend.modules.group.entity.GroupStatus;
import com.doan.backend.modules.group.repository.GroupMemberRepository;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.modules.task.dto.request.CreateTaskRequest;
import com.doan.backend.modules.task.dto.request.UpdateTaskStatusRequest;
import com.doan.backend.modules.task.dto.response.TaskResponse;
import com.doan.backend.modules.task.entity.TaskEntity;
import com.doan.backend.modules.task.entity.TaskPriority;
import com.doan.backend.modules.task.entity.TaskStatus;
import com.doan.backend.modules.task.event.TaskEventPublisher;
import com.doan.backend.modules.task.mapper.TaskMapper;
import com.doan.backend.modules.task.repository.TaskRepository;
import com.doan.backend.modules.task.service.impl.TaskServiceImpl;
import com.doan.backend.security.FirebaseUserPrincipal;
import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.Instant;
import java.util.*;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class TaskServiceTest {

    @Mock
    private TaskRepository taskRepository;
    @Mock
    private GroupRepository groupRepository;
    @Mock
    private GroupMemberRepository groupMemberRepository;
    @Mock
    private TaskMapper taskMapper;
    @Mock
    private TaskEventPublisher eventPublisher;

    @InjectMocks
    private TaskServiceImpl taskService;

    private UUID groupId;
    private UUID taskId;
    private String leaderUid;
    private String memberUid;
    private FirebaseUserPrincipal leaderPrincipal;
    private FirebaseUserPrincipal memberPrincipal;
    private GroupEntity group;
    private TaskEntity task;

    @BeforeEach
    void setUp() {
        groupId = UUID.randomUUID();
        taskId = UUID.randomUUID();
        leaderUid = "leader-uid";
        memberUid = "member-uid";

        leaderPrincipal = new FirebaseUserPrincipal(leaderUid, "leader@test.com", Role.STUDENT);
        memberPrincipal = new FirebaseUserPrincipal(memberUid, "member@test.com", Role.STUDENT);

        group = GroupEntity.builder()
                .id(groupId)
                .name("Test Group")
                .leaderId(leaderUid)
                .status(GroupStatus.REGISTERED)
                .build();

        task = TaskEntity.builder()
                .id(taskId)
                .groupId(groupId)
                .title("Test Task")
                .description("Description")
                .status(TaskStatus.TODO)
                .priority(TaskPriority.MEDIUM)
                .createdBy(leaderUid)
                .createdAt(Instant.now())
                .updatedAt(Instant.now())
                .assigneeIds(new HashSet<>(Set.of(memberUid)))
                .build();
    }

    @Test
    void createTask_asLeader_success() {
        CreateTaskRequest request = new CreateTaskRequest();
        request.setTitle("New Task");
        request.setDescription("Task desc");
        request.setPriority("high");
        request.setAssigneeIds(new HashSet<>(Set.of(memberUid)));

        when(groupRepository.findById(groupId)).thenReturn(Optional.of(group));
        when(groupMemberRepository.findUserIdsInGroup(eq(groupId), anyList()))
                .thenReturn(List.of(memberUid));
        when(taskRepository.save(any(TaskEntity.class))).thenAnswer(inv -> {
            TaskEntity e = inv.getArgument(0);
            e.setId(UUID.randomUUID());
            return e;
        });
        when(taskMapper.toResponse(any(TaskEntity.class))).thenAnswer(inv -> {
            TaskEntity e = inv.getArgument(0);
            return TaskResponse.builder()
                    .id(e.getId())
                    .title(e.getTitle())
                    .status(e.getStatus())
                    .priority(e.getPriority())
                    .build();
        });

        TaskResponse response = taskService.createTask(groupId, request, leaderPrincipal);

        assertThat(response.getTitle()).isEqualTo("New Task");
        verify(taskRepository).save(any(TaskEntity.class));
    }

    @Test
    void createTask_notLeader_throws() {
        CreateTaskRequest request = new CreateTaskRequest();
        request.setTitle("Task");
        request.setAssigneeIds(new HashSet<>());

        when(groupRepository.findById(groupId)).thenReturn(Optional.of(group));

        assertThatThrownBy(() -> taskService.createTask(groupId, request, memberPrincipal))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.NOT_GROUP_LEADER));
    }

    @Test
    void createTask_assigneeNotMember_throws() {
        String nonMember = "non-member";
        CreateTaskRequest request = new CreateTaskRequest();
        request.setTitle("Task");
        request.setAssigneeIds(new HashSet<>(Set.of(nonMember)));

        when(groupRepository.findById(groupId)).thenReturn(Optional.of(group));
        when(groupMemberRepository.findUserIdsInGroup(eq(groupId), eq(List.of(nonMember))))
                .thenReturn(List.of());

        assertThatThrownBy(() -> taskService.createTask(groupId, request, leaderPrincipal))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.TASK_ASSIGNEE_NOT_MEMBER));
    }

    @Test
    void listByGroup_asMember_success() {
        when(groupRepository.findById(groupId)).thenReturn(Optional.of(group));
        when(groupMemberRepository.existsByGroupIdAndUserId(groupId, memberUid)).thenReturn(true);
        when(taskRepository.findByGroupId(groupId)).thenReturn(List.of(task));
        when(taskMapper.toResponse(task)).thenReturn(TaskResponse.builder()
                .id(taskId)
                .title("Test Task")
                .status(TaskStatus.TODO)
                .priority(TaskPriority.MEDIUM)
                .build());

        List<TaskResponse> result = taskService.listByGroup(groupId, null, memberPrincipal);

        assertThat(result).hasSize(1);
        assertThat(result.get(0).getTitle()).isEqualTo("Test Task");
    }

    @Test
    void updateStatus_asAssignee_success() {
        UpdateTaskStatusRequest request = UpdateTaskStatusRequest.builder()
                .status("done")
                .build();

        when(groupRepository.findById(groupId)).thenReturn(Optional.of(group));
        when(taskRepository.findById(taskId)).thenReturn(Optional.of(task));
        when(taskRepository.save(any(TaskEntity.class))).thenReturn(task);
        when(taskMapper.toResponse(any(TaskEntity.class))).thenReturn(TaskResponse.builder()
                .id(taskId)
                .status(TaskStatus.DONE)
                .build());

        TaskResponse result = taskService.updateStatus(taskId, request, memberPrincipal);

        assertThat(result.getStatus()).isEqualTo(TaskStatus.DONE);
    }

    @Test
    void deleteTask_asLeader_success() {
        when(groupRepository.findById(groupId)).thenReturn(Optional.of(group));
        when(taskRepository.findById(taskId)).thenReturn(Optional.of(task));
        doNothing().when(taskRepository).delete(task);

        taskService.deleteTask(taskId, leaderPrincipal);

        verify(taskRepository).delete(task);
    }

    @Test
    void deleteTask_asNonLeader_throws() {
        String outsider = "outsider";
        FirebaseUserPrincipal outsiderPrincipal = new FirebaseUserPrincipal(outsider, "outsider@test.com", Role.STUDENT);

        when(taskRepository.findById(taskId)).thenReturn(Optional.of(task));
        when(groupRepository.findById(groupId)).thenReturn(Optional.of(group));

        assertThatThrownBy(() -> taskService.deleteTask(taskId, outsiderPrincipal))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.NOT_GROUP_LEADER));
    }
}
