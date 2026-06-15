package com.doan.backend.modules.joinrequest.mapper;

import com.doan.backend.modules.joinrequest.dto.response.JoinRequestResponse;
import com.doan.backend.modules.joinrequest.entity.JoinRequestEntity;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface JoinRequestMapper {

    @Mapping(target = "displayName", ignore = true)
    JoinRequestResponse toResponse(JoinRequestEntity entity);
}
