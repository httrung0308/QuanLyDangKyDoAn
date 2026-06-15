package com.doan.backend.modules.topic.dto.response;

import com.doan.backend.modules.topic.dto.request.TopicImportRowRequest;
import lombok.Builder;
import lombok.Data;

import java.util.List;

@Data
@Builder
public class TopicImportPreviewResponse {
    private List<TopicImportRowRequest> rows;
    private List<String> failedRows;
}
