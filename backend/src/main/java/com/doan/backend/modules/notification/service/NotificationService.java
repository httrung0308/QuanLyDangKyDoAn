package com.doan.backend.modules.notification.service;

import com.doan.backend.common.dto.PageResponse;
import com.doan.backend.modules.notification.dto.response.NotificationResponse;
import org.springframework.data.domain.Pageable;

import java.util.UUID;

public interface NotificationService {

    NotificationResponse create(String userId, String type, String title, String body,
                                UUID referenceId, String referenceType);

    PageResponse<NotificationResponse> listMine(String userId, Boolean unreadOnly, Pageable pageable);

    long countUnread(String userId);

    NotificationResponse markRead(UUID id, String userId);

    int markAllRead(String userId);

    void delete(UUID id, String userId);
}
