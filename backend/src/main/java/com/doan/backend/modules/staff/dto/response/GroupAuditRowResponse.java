package com.doan.backend.modules.staff.dto.response;

import java.time.Instant;
import java.util.UUID;

public record GroupAuditRowResponse(
        UUID id,
        String name,
        String leaderId,
        String leaderDisplayName,
        String status,
        int memberCount,
        String registrationStatus,
        UUID topicId,
        String topicTitle,
        Instant createdAt
) {
}
