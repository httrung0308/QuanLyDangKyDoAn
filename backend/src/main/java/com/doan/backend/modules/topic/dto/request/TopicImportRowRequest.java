package com.doan.backend.modules.topic.dto.request;

import lombok.Data;

@Data
public class TopicImportRowRequest {
    private String title;
    private String description;
    private String technologies;
    private String difficulty;
    private Integer maxGroups;
}
