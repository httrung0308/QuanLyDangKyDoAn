package com.doan.backend.modules.user.mapper;

import com.doan.backend.modules.user.dto.request.RegisterUserRequest;
import com.doan.backend.modules.user.dto.request.UpdateUserRequest;
import com.doan.backend.modules.user.dto.response.UserResponse;
import com.doan.backend.modules.user.dto.response.UserSummaryResponse;
import com.doan.backend.modules.user.entity.UserEntity;
import org.mapstruct.BeanMapping;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.NullValuePropertyMappingStrategy;

/**
 * MapStruct mapper. Implementation class {@code UserMapperImpl} is generated at
 * build time by the mapstruct-processor annotation processor.
 */
@Mapper(componentModel = "spring")
public interface UserMapper {

    UserResponse toResponse(UserEntity entity);

    UserSummaryResponse toSummary(UserEntity entity);

    /**
     * Build a new entity from a register request. {@code id}, {@code email},
     * {@code role}, {@code isActive}, timestamps are set by the service layer —
     * do NOT trust the request for these fields.
     */
    @Mapping(target = "id", ignore = true)
    @Mapping(target = "email", ignore = true)
    @Mapping(target = "role", ignore = true)
    @Mapping(target = "isActive", ignore = true)
    @Mapping(target = "mustChangePassword", ignore = true)
    @Mapping(target = "fcmToken", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    UserEntity toEntity(RegisterUserRequest request);

    /**
     * Idempotent re-register path: update mutable profile fields from a
     * register request without touching id/email/role/mssv.
     */
    @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    @Mapping(target = "id", ignore = true)
    @Mapping(target = "email", ignore = true)
    @Mapping(target = "role", ignore = true)
    @Mapping(target = "isActive", ignore = true)
    @Mapping(target = "mustChangePassword", ignore = true)
    @Mapping(target = "fcmToken", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    void updateEntityFromRegister(@MappingTarget UserEntity entity, RegisterUserRequest request);

    /**
     * Partial update from PATCH /me — null fields in the request are skipped so
     * callers can send only the fields they want to change.
     */
    @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    @Mapping(target = "id", ignore = true)
    @Mapping(target = "email", ignore = true)
    @Mapping(target = "role", ignore = true)
    @Mapping(target = "mssv", ignore = true)
    @Mapping(target = "dob", ignore = true)
    @Mapping(target = "isActive", ignore = true)
    @Mapping(target = "mustChangePassword", ignore = true)
    @Mapping(target = "fcmToken", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    void updateEntity(@MappingTarget UserEntity entity, UpdateUserRequest request);
}
