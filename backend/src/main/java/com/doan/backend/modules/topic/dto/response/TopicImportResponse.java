package com.doan.backend.modules.topic.dto.response;

import lombok.Builder;
import lombok.Data;

import java.util.List;

@Data
@Builder
public class TopicImportResponse {
    private int successCount;
    private int failedCount;
    private List<String> failedRows;
}
