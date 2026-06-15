package com.doan.backend.modules.topic.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.UUID;

/** Lightweight projection used in list endpoints. */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class TopicSummaryResponse {

    private UUID id;
    private UUID courseId;
    private String title;
    private String difficulty;
    private Integer maxGroups;
    private Integer currentGroups;
    private String lecturerId;
    private Boolean isCustom;
    private String proposedBy;
    private UUID proposingGroupId;
    private String proposingGroupName;
    private String status;
}
