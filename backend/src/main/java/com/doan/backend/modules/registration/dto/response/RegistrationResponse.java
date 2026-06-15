package com.doan.backend.modules.registration.dto.response;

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
public class RegistrationResponse {

    private UUID id;
    private UUID groupId;
    private String groupName;
    private UUID topicId;
    private String topicTitle;
    private UUID courseId;
    private String status;
    private String rejectionReason;
    private String reviewedBy;
    private Instant submittedAt;
    private Instant reviewedAt;
}
