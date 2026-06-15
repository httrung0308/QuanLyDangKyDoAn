package com.doan.backend.modules.notification;

import com.doan.backend.modules.notification.dto.response.NotificationResponse;
import com.doan.backend.modules.notification.entity.NotificationEntity;
import com.doan.backend.modules.notification.mapper.NotificationMapper;
import com.doan.backend.modules.notification.repository.NotificationRepository;
import com.doan.backend.modules.notification.service.impl.NotificationServiceImpl;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class NotificationServiceTest {

    @Mock
    private NotificationRepository notificationRepository;
    @Mock
    private NotificationMapper notificationMapper;

    @InjectMocks
    private NotificationServiceImpl notificationService;

    private String userId;
    private UUID notificationId;
    private NotificationEntity notification;

    @BeforeEach
    void setUp() {
        userId = "user-uid";
        notificationId = UUID.randomUUID();

        notification = NotificationEntity.builder()
                .id(notificationId)
                .userId(userId)
                .type("REGISTRATION_APPROVED")
                .title("Registration Approved")
                .body("Your registration has been approved")
                .referenceId(UUID.randomUUID())
                .referenceType("REGISTRATION")
                .isRead(false)
                .createdAt(Instant.now())
                .build();
    }

    @Test
    void create_notification_success() {
        when(notificationRepository.save(any(NotificationEntity.class))).thenAnswer(inv -> {
            NotificationEntity e = inv.getArgument(0);
            e.setId(UUID.randomUUID());
            return e;
        });
        when(notificationMapper.toResponse(any(NotificationEntity.class))).thenReturn(
                NotificationResponse.builder()
                        .id(UUID.randomUUID())
                        .title("Test Title")
                        .body("Test Body")
                        .isRead(false)
                        .build());

        NotificationResponse response = notificationService.create(
                userId, "REGISTRATION_APPROVED", "Test Title", "Test Body",
                UUID.randomUUID(), "REGISTRATION");

        assertThat(response).isNotNull();
        verify(notificationRepository).save(any(NotificationEntity.class));
    }

    @Test
    void listMine_withUnreadFilter_success() {
        Pageable pageable = PageRequest.of(0, 20);
        Page<NotificationEntity> page = new PageImpl<>(List.of(notification), pageable, 1);

        when(notificationRepository.findByUserIdAndIsReadOrderByCreatedAtDesc(userId, false, pageable))
                .thenReturn(page);
        when(notificationMapper.toResponse(any())).thenReturn(NotificationResponse.builder()
                .id(notificationId).isRead(false).build());

        var result = notificationService.listMine(userId, true, pageable);

        assertThat(result.getItems().size()).isEqualTo(1);
    }

    @Test
    void markRead_asOwner_success() {
        when(notificationRepository.findById(notificationId)).thenReturn(Optional.of(notification));
        when(notificationRepository.save(any(NotificationEntity.class))).thenReturn(notification);
        when(notificationMapper.toResponse(any())).thenReturn(NotificationResponse.builder()
                .id(notificationId).isRead(true).build());

        NotificationResponse response = notificationService.markRead(notificationId, userId);

        assertThat(response).isNotNull();
        verify(notificationRepository).save(notification);
    }

    @Test
    void markRead_asNonOwner_throws() {
        when(notificationRepository.findById(notificationId)).thenReturn(Optional.of(notification));

        assertThatThrownBy(() -> notificationService.markRead(notificationId, "other-user"))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.NOTIFICATION_ACCESS_DENIED));
    }

    @Test
    void markAllRead_updatesMultiple() {
        NotificationEntity notif2 = NotificationEntity.builder()
                .id(UUID.randomUUID())
                .userId(userId)
                .type("TASK_ASSIGNED")
                .title("Task Assigned")
                .body("You have a new task")
                .isRead(false)
                .createdAt(Instant.now())
                .build();

        when(notificationRepository.markAllReadByUserId(userId)).thenReturn(2);

        int updated = notificationService.markAllRead(userId);

        assertThat(updated).isEqualTo(2);
    }

    @Test
    void delete_asOwner_success() {
        when(notificationRepository.findById(notificationId)).thenReturn(Optional.of(notification));
        doNothing().when(notificationRepository).delete(notification);

        notificationService.delete(notificationId, userId);

        verify(notificationRepository).delete(notification);
    }

    @Test
    void delete_asNonOwner_throws() {
        when(notificationRepository.findById(notificationId)).thenReturn(Optional.of(notification));

        assertThatThrownBy(() -> notificationService.delete(notificationId, "other-user"))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.NOTIFICATION_ACCESS_DENIED));
    }

    @Test
    void countUnread_returnsCorrectCount() {
        when(notificationRepository.countByUserIdAndIsRead(userId, false)).thenReturn(5L);

        long count = notificationService.countUnread(userId);

        assertThat(count).isEqualTo(5L);
    }
}
