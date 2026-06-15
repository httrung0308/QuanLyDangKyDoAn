package com.doan.backend.modules.document.dto.response;

import lombok.Builder;
import lombok.Data;

import java.time.Instant;
import java.util.UUID;

@Data
@Builder
public class GroupDocumentResponse {
    private UUID id;
    private UUID groupId;
    private String name;
    private String downloadUrl;
    private String storagePath;
    private String fileType;
    private long sizeBytes;
    private String uploadedBy;
    private String uploadedByName;
    private Instant createdAt;
}
