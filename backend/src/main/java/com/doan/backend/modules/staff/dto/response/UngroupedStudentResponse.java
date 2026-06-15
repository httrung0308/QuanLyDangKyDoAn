package com.doan.backend.modules.staff.dto.response;

public record UngroupedStudentResponse(
        String userId,
        String mssv,
        String displayName,
        Boolean active
) {
}
