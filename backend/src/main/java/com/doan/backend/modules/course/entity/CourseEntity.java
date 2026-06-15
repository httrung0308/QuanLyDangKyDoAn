package com.doan.backend.modules.course.entity;

import com.doan.backend.modules.course.dto.CourseMilestoneDto;
import jakarta.persistence.CollectionTable;
import jakarta.persistence.Column;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.Fetch;
import org.hibernate.annotations.FetchMode;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.annotations.UpdateTimestamp;
import org.hibernate.type.SqlTypes;

import java.time.Instant;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;

/**
 * Module-private by convention: only repository/mapper/service within
 * {@code modules.course} may reference this entity.
 */
@Entity
@Table(name = "courses")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CourseEntity {

    @Id
    @Column(name = "id", nullable = false, updatable = false)
    private UUID id;

    @Column(name = "name", nullable = false)
    private String name;

    @Column(name = "code", nullable = false)
    private String code;

    @Column(name = "semester", nullable = false)
    private String semester;

    @Column(name = "academic_year", nullable = false)
    private String academicYear;

    @Column(name = "faculty", nullable = false)
    private String faculty;

    @Column(name = "min_group_size", nullable = false)
    private Integer minGroupSize;

    @Column(name = "max_group_size", nullable = false)
    private Integer maxGroupSize;

    @Column(name = "allow_custom_topic", nullable = false)
    private Boolean allowCustomTopic;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "milestones", nullable = false, columnDefinition = "jsonb")
    @Builder.Default
    private List<CourseMilestoneDto> milestones = new ArrayList<>();

    /**
     * PostgreSQL TEXT[] mapped via Hibernate 6+ {@code @JdbcTypeCode(ARRAY)}.
     * Order is preserved (List, not Set).
     */
    @JdbcTypeCode(SqlTypes.ARRAY)
    @Column(name = "enrolled_classes", nullable = false, columnDefinition = "text[]")
    @Builder.Default
    private List<String> enrolledClasses = new ArrayList<>();

    @JdbcTypeCode(SqlTypes.ARRAY)
    @Column(name = "enrolled_mssv", nullable = false, columnDefinition = "text[]")
    @Builder.Default
    private List<String> enrolledMssv = new ArrayList<>();

    @Column(name = "status", nullable = false)
    @Builder.Default
    private String status = CourseStatus.ACTIVE;

    /**
     * Lecturer ids stored as a flat join table {@code course_lecturers}. We avoid
     * @ManyToMany with UserEntity to keep the user module's entity private.
     * SUBSELECT fetch sidesteps the N+1 problem on list queries.
     */
    @ElementCollection(fetch = FetchType.LAZY)
    @CollectionTable(name = "course_lecturers", joinColumns = @JoinColumn(name = "course_id"))
    @Column(name = "lecturer_id", nullable = false)
    @Fetch(FetchMode.SUBSELECT)
    @Builder.Default
    private Set<String> lecturerIds = new HashSet<>();

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;
}
