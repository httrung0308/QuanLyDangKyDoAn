package com.doan.backend.modules.notification.mapper;

import com.doan.backend.modules.notification.dto.response.NotificationResponse;
import com.doan.backend.modules.notification.entity.NotificationEntity;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface NotificationMapper {

    NotificationResponse toResponse(NotificationEntity entity);
}
