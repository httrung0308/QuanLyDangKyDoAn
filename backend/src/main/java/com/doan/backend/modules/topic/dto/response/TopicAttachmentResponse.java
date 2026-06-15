package com.doan.backend.modules.topic.dto.response;

import lombok.Builder;
import lombok.Data;

import java.time.Instant;
import java.util.UUID;

@Data
@Builder
public class TopicAttachmentResponse {
    private UUID id;
    private UUID topicId;
    private String fileName;
    private String downloadUrl;
    private String storagePath;
    private String fileType;
    private Long sizeBytes;
    private String uploadedBy;
    private Instant uploadedAt;
}
