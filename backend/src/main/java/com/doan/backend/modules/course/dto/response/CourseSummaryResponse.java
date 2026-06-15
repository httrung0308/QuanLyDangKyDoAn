package com.doan.backend.modules.course.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.UUID;

/** Lightweight projection for list endpoints. */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CourseSummaryResponse {

    private UUID id;
    private String name;
    private String code;
    private String semester;
    private String academicYear;
    private String faculty;
    private String status;
    private Boolean allowCustomTopic;
    private Integer lecturerCount;
}
