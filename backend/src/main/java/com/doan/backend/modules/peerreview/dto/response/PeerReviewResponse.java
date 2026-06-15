package com.doan.backend.modules.peerreview.dto.response;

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
public class PeerReviewResponse {

    private UUID id;
    private UUID groupId;
    private UUID courseId;
    private String reviewerId;
    private String revieweeId;
    private Short contribution;
    private Short cooperation;
    private Short punctuality;
    private String comment;
    private Boolean anonymous;
    private Instant createdAt;
}
