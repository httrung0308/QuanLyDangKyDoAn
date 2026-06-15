package com.doan.backend.modules.registration.mapper;

import com.doan.backend.modules.registration.dto.response.RegistrationResponse;
import com.doan.backend.modules.registration.entity.RegistrationEntity;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface RegistrationMapper {

    @Mapping(target = "groupName", ignore = true)
    @Mapping(target = "topicTitle", ignore = true)
    RegistrationResponse toResponse(RegistrationEntity entity);
}
