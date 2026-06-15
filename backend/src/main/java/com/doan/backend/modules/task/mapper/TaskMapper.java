package com.doan.backend.modules.task.mapper;

import com.doan.backend.modules.task.dto.response.TaskResponse;
import com.doan.backend.modules.task.entity.TaskEntity;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface TaskMapper {

    TaskResponse toResponse(TaskEntity entity);
}
