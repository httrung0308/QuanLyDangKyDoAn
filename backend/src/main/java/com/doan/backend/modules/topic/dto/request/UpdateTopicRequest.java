package com.doan.backend.modules.topic.dto.request;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

/** Partial update; null fields stay unchanged. Status flow goes through approve/reject endpoints. */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonIgnoreProperties(ignoreUnknown = true)
public class UpdateTopicRequest {

    @Size(max = 200)
    private String title;

    @Size(max = 4000)
    private String description;

    private List<String> technologies;

    private String difficulty;

    @Min(1)
    private Integer maxGroups;
}
