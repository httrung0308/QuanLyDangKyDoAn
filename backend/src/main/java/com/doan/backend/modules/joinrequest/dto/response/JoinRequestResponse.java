package com.doan.backend.modules.joinrequest.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.Instant;
import java.util.UUID;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class JoinRequestResponse {

    private UUID id;
    private UUID groupId;
    private String userId;
    private String displayName;
    private String status;
    private Instant requestedAt;
    private Instant respondedAt;
}
