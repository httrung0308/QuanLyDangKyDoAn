package com.doan.backend.modules.topic.dto.request;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class CreateTopicAttachmentRequest {

    @NotBlank
    private String fileName;

    @NotBlank
    private String downloadUrl;

    @NotBlank
    private String storagePath;

    @NotBlank
    private String fileType;

    @Min(1)
    @Max(10_485_760)
    private long sizeBytes;
}
