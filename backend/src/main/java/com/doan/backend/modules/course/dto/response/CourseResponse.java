package com.doan.backend.modules.course.dto.response;

import com.doan.backend.modules.course.dto.CourseMilestoneDto;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CourseResponse {

    private UUID id;
    private String name;
    private String code;
    private String semester;
    private String academicYear;
    private String faculty;
    private Integer minGroupSize;
    private Integer maxGroupSize;
    private Boolean allowCustomTopic;
    private List<CourseMilestoneDto> milestones;
    private List<String> enrolledClasses;
    private List<String> enrolledMssv;
    private List<String> lecturerIds;
    private String status;
    private Instant createdAt;
    private Instant updatedAt;
}
