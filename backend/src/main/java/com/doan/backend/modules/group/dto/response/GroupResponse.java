package com.doan.backend.modules.group.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class GroupResponse {

    private UUID id;
    private String name;
    private UUID courseId;
    private String leaderId;
    private String inviteCode;
    private String status;
    private List<GroupMemberResponse> members;
    private Instant createdAt;
    private Instant updatedAt;
}
