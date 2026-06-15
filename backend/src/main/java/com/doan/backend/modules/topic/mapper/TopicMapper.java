package com.doan.backend.modules.topic.mapper;

import com.doan.backend.modules.topic.dto.request.CreateTopicRequest;
import com.doan.backend.modules.topic.dto.response.TopicResponse;
import com.doan.backend.modules.topic.dto.response.TopicSummaryResponse;
import com.doan.backend.modules.topic.entity.TopicEntity;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface TopicMapper {

    TopicResponse toResponse(TopicEntity entity);

    TopicSummaryResponse toSummary(TopicEntity entity);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "courseId", ignore = true)
    @Mapping(target = "currentGroups", ignore = true)
    @Mapping(target = "lecturerId", ignore = true)
    @Mapping(target = "isCustom", ignore = true)
    @Mapping(target = "proposedBy", ignore = true)
    @Mapping(target = "proposingGroupId", ignore = true)
    @Mapping(target = "status", ignore = true)
    @Mapping(target = "rejectionReason", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    TopicEntity toEntity(CreateTopicRequest request);
}
