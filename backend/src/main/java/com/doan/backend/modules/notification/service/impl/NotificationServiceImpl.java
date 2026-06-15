package com.doan.backend.modules.notification.service.impl;

import com.doan.backend.common.dto.PageResponse;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.notification.dto.response.NotificationResponse;
import com.doan.backend.modules.notification.entity.NotificationEntity;
import com.doan.backend.modules.notification.mapper.NotificationMapper;
import com.doan.backend.modules.notification.repository.NotificationRepository;
import com.doan.backend.modules.notification.service.NotificationService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class NotificationServiceImpl implements NotificationService {

    private final NotificationRepository notificationRepository;
    private final NotificationMapper notificationMapper;

    @Override
    @Transactional
    public NotificationResponse create(String userId, String type, String title, String body,
                                       UUID referenceId, String referenceType) {
        NotificationEntity entity = NotificationEntity.builder()
                .id(UUID.randomUUID())
                .userId(userId)
                .type(type)
                .title(title)
                .body(body)
                .referenceId(referenceId)
                .referenceType(referenceType)
                .isRead(false)
                .build();
        NotificationEntity saved = notificationRepository.save(entity);
        return notificationMapper.toResponse(saved);
    }

    @Override
    @Transactional(readOnly = true)
    public PageResponse<NotificationResponse> listMine(String userId, Boolean unreadOnly, Pageable pageable) {
        Page<NotificationEntity> page = Boolean.TRUE.equals(unreadOnly)
                ? notificationRepository.findByUserIdAndIsReadOrderByCreatedAtDesc(userId, false, pageable)
                : notificationRepository.findByUserIdOrderByCreatedAtDesc(userId, pageable);
        return PageResponse.of(page, notificationMapper::toResponse);
    }

    @Override
    @Transactional(readOnly = true)
    public long countUnread(String userId) {
        return notificationRepository.countByUserIdAndIsRead(userId, false);
    }

    @Override
    @Transactional
    public NotificationResponse markRead(UUID id, String userId) {
        NotificationEntity entity = loadOwnedOrThrow(id, userId);
        if (!Boolean.TRUE.equals(entity.getIsRead())) {
            entity.setIsRead(true);
            entity = notificationRepository.save(entity);
        }
        return notificationMapper.toResponse(entity);
    }

    @Override
    @Transactional
    public int markAllRead(String userId) {
        int updated = notificationRepository.markAllReadByUserId(userId);
        log.debug("Marked {} notifications as read for user {}", updated, userId);
        return updated;
    }

    @Override
    @Transactional
    public void delete(UUID id, String userId) {
        NotificationEntity entity = loadOwnedOrThrow(id, userId);
        notificationRepository.delete(entity);
    }

    private NotificationEntity loadOwnedOrThrow(UUID id, String userId) {
        NotificationEntity entity = notificationRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.NOTIFICATION_NOT_FOUND));
        if (!entity.getUserId().equals(userId)) {
            throw new AppException(ErrorCode.NOTIFICATION_ACCESS_DENIED);
        }
        return entity;
    }
}
