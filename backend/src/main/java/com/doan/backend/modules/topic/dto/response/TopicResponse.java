package com.doan.backend.modules.topic.dto.response;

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
public class TopicResponse {

    private UUID id;
    private UUID courseId;
    private String title;
    private String description;
    private List<String> technologies;
    private String difficulty;
    private Integer maxGroups;
    private Integer currentGroups;
    private String lecturerId;
    private Boolean isCustom;
    private String proposedBy;
    private UUID proposingGroupId;
    private String proposingGroupName;
    private String status;
    private String rejectionReason;
    private List<TopicAttachmentResponse> attachments;
    private Instant createdAt;
    private Instant updatedAt;
}
