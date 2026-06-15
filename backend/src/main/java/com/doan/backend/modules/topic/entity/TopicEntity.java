package com.doan.backend.modules.topic.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.annotations.UpdateTimestamp;
import org.hibernate.type.SqlTypes;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

/** Module-private: only {@code modules.topic} may import. */
@Entity
@Table(name = "topics")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class TopicEntity {

    @Id
    @Column(name = "id", nullable = false, updatable = false)
    private UUID id;

    @Column(name = "course_id", nullable = false)
    private UUID courseId;

    @Column(name = "title", nullable = false)
    private String title;

    @Column(name = "description")
    private String description;

    /** PostgreSQL JSONB; mapped via Hibernate 6+ JSON support (Jackson on classpath). */
    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "technologies", nullable = false, columnDefinition = "jsonb")
    @Builder.Default
    private List<String> technologies = new ArrayList<>();

    @Column(name = "difficulty", nullable = false)
    private String difficulty;

    @Column(name = "max_groups", nullable = false)
    private Integer maxGroups;

    @Column(name = "current_groups", nullable = false)
    private Integer currentGroups;

    /** Owning lecturer's uid (FK to users.id; cross-module reference by id only). */
    @Column(name = "lecturer_id", nullable = false)
    private String lecturerId;

    @Column(name = "is_custom", nullable = false)
    private Boolean isCustom;

    /** Student uid for custom-proposed topics; null otherwise. */
    @Column(name = "proposed_by")
    private String proposedBy;

    /** Group that proposed this custom topic; null for lecturer/admin topics. */
    @Column(name = "proposing_group_id")
    private UUID proposingGroupId;

    @Column(name = "status", nullable = false)
    @Builder.Default
    private String status = TopicStatus.APPROVED;

    @Column(name = "rejection_reason")
    private String rejectionReason;

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;
}
