package com.doan.backend.modules.staff.dto.response;

import java.util.List;
import java.util.UUID;

public record GroupAuditDetailResponse(
        UUID id,
        String name,
        String leaderId,
        String leaderDisplayName,
        String status,
        List<GroupMemberAuditResponse> members,
        List<GroupRegistrationAuditResponse> registrationHistory
) {
}
