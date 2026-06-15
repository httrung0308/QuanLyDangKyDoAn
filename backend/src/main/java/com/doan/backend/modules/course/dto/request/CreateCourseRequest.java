package com.doan.backend.modules.course.dto.request;

import com.doan.backend.modules.course.dto.CourseMilestoneDto;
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

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonIgnoreProperties(ignoreUnknown = true)
public class CreateCourseRequest {

    @NotBlank
    @Size(max = 200)
    private String name;

    @NotBlank
    @Size(max = 50)
    private String code;

    @NotBlank
    @Size(max = 20)
    private String semester;

    @NotBlank
    @Size(max = 20)
    private String academicYear;

    @NotBlank
    @Size(max = 200)
    private String faculty;

    @Min(1)
    @Builder.Default
    private Integer minGroupSize = 2;

    @Min(1)
    @Builder.Default
    private Integer maxGroupSize = 5;

    @Builder.Default
    private Boolean allowCustomTopic = Boolean.FALSE;

    @Builder.Default
    private List<CourseMilestoneDto> milestones = new ArrayList<>();

    @Builder.Default
    private List<String> enrolledClasses = new ArrayList<>();

    @Builder.Default
    private List<String> enrolledMssv = new ArrayList<>();

    /** Optional on create (admin can attach lecturers later via update). */
    @Builder.Default
    private List<String> lecturerIds = new ArrayList<>();
}
