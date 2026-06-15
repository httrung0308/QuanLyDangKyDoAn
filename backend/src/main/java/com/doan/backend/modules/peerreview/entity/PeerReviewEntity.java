package com.doan.backend.modules.peerreview.entity;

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

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "peer_reviews")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class PeerReviewEntity {

    @Id
    @Column(name = "id", nullable = false, updatable = false)
    private UUID id;

    @Column(name = "group_id", nullable = false)
    private UUID groupId;

    @Column(name = "course_id", nullable = false)
    private UUID courseId;

    @Column(name = "reviewer_id", nullable = false)
    private String reviewerId;

    @Column(name = "reviewee_id", nullable = false)
    private String revieweeId;

    @Column(name = "contribution", nullable = false)
    private Short contribution;

    @Column(name = "cooperation", nullable = false)
    private Short cooperation;

    @Column(name = "punctuality", nullable = false)
    private Short punctuality;

    @Column(name = "comment")
    private String comment;

    @Column(name = "is_anonymous", nullable = false)
    @Builder.Default
    private Boolean anonymous = Boolean.TRUE;

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;
}
