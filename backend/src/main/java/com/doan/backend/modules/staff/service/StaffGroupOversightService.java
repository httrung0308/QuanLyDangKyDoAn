package com.doan.backend.modules.staff.service;

import com.doan.backend.common.dto.PageResponse;
import com.doan.backend.modules.staff.dto.response.GroupAuditDetailResponse;
import com.doan.backend.modules.staff.dto.response.UngroupedStudentResponse;
import com.doan.backend.security.FirebaseUserPrincipal;

import java.util.UUID;

public interface StaffGroupOversightService {

    GroupAuditDetailResponse getGroupDetail(UUID courseId, UUID groupId, FirebaseUserPrincipal principal);

    PageResponse<UngroupedStudentResponse> getUngroupedStudents(
            UUID courseId,
            FirebaseUserPrincipal principal,
            int page,
            int size);
}
