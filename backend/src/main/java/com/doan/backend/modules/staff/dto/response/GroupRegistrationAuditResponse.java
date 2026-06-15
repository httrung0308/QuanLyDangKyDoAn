package com.doan.backend.modules.staff.dto.response;

import java.time.Instant;
import java.util.UUID;

public record GroupRegistrationAuditResponse(
        UUID id,
        UUID topicId,
        String topicTitle,
        String status,
        String rejectionReason,
        Instant submittedAt,
        Instant reviewedAt
) {
}
