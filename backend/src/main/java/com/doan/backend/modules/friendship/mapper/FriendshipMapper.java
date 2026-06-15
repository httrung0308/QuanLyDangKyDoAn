package com.doan.backend.modules.friendship.mapper;

import com.doan.backend.modules.friendship.dto.response.FriendshipResponse;
import com.doan.backend.modules.friendship.entity.FriendshipEntity;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface FriendshipMapper {

    @Mapping(target = "otherUser", ignore = true)
    FriendshipResponse toResponse(FriendshipEntity entity);
}
