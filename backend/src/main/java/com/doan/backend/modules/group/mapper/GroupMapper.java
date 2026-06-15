package com.doan.backend.modules.group.mapper;

import com.doan.backend.modules.group.dto.response.GroupMemberResponse;
import com.doan.backend.modules.group.dto.response.GroupResponse;
import com.doan.backend.modules.group.dto.response.GroupSummaryResponse;
import com.doan.backend.modules.group.entity.GroupEntity;
import com.doan.backend.modules.group.entity.GroupMemberEntity;
import org.mapstruct.BeanMapping;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.NullValuePropertyMappingStrategy;

import java.util.List;

@Mapper(componentModel = "spring")
public interface GroupMapper {

    @Mapping(target = "members", source = "members")
    GroupResponse toResponse(GroupEntity entity);

    List<GroupMemberResponse> toMemberResponses(List<GroupMemberEntity> members);

    @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    @Mapping(target = "id", ignore = true)
    @Mapping(target = "courseId", ignore = true)
    @Mapping(target = "leaderId", ignore = true)
    @Mapping(target = "inviteCode", ignore = true)
    @Mapping(target = "status", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    @Mapping(target = "members", ignore = true)
    void updateEntity(@MappingTarget GroupEntity entity, String name);

    GroupSummaryResponse toSummary(GroupEntity entity, int memberCount);
}
