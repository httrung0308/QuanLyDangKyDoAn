package com.doan.backend.modules.topic.dto.request;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonIgnoreProperties(ignoreUnknown = true)
public class CreateTopicRequest {

    @NotBlank
    @Size(max = 200)
    private String title;

    @Size(max = 4000)
    private String description;

    @Builder.Default
    private List<String> technologies = new ArrayList<>();

    /** {@code easy|medium|hard} — validated server-side. */
    @NotBlank
    private String difficulty;

    @Min(1)
    @Builder.Default
    private Integer maxGroups = 1;

    /**
     * Lecturer uid that owns this topic. Ignored when caller is student
     * (server forces lecturer = first lecturer of the course or null on pending).
     */
    private String lecturerId;

    /** Required for student custom topic proposals; ignored for lecturer/admin topics. */
    private UUID proposingGroupId;
}
