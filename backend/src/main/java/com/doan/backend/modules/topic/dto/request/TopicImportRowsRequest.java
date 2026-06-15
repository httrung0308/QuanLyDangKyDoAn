package com.doan.backend.modules.topic.dto.request;

import lombok.Data;

import java.util.ArrayList;
import java.util.List;

@Data
public class TopicImportRowsRequest {
    private List<TopicImportRowRequest> rows = new ArrayList<>();
}
