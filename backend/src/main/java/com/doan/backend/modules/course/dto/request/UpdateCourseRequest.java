package com.doan.backend.modules.course.dto.request;

import com.doan.backend.modules.course.dto.CourseMilestoneDto;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

/** Partial update; null fields are skipped. {@code code} is immutable post-create. */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonIgnoreProperties(ignoreUnknown = true)
public class UpdateCourseRequest {

    @Size(max = 200)
    private String name;

    @Size(max = 20)
    private String semester;

    @Size(max = 20)
    private String academicYear;

    @Size(max = 200)
    private String faculty;

    @Min(1)
    private Integer minGroupSize;

    @Min(1)
    private Integer maxGroupSize;

    private Boolean allowCustomTopic;

    /** Replaces course timeline milestones when non-null. */
    private List<CourseMilestoneDto> milestones;

    /** Replaces enrolled student MSSV list when non-null. */
    private List<String> enrolledMssv;

    /** {@code active} or {@code archived}; null leaves status unchanged. */
    private String status;

    /** Replaces lecturers list when non-null. */
    private List<String> lecturerIds;
}
