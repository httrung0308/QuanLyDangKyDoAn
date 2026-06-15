package com.doan.backend.modules.staff.dto.response;

import java.time.Instant;

public record GroupMemberAuditResponse(
        String userId,
        String displayName,
        String mssv,
        String role,
        Instant joinedAt
) {
}
