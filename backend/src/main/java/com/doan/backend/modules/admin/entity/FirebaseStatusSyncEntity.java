package com.doan.backend.modules.admin.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.CreationTimestamp;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "firebase_status_sync_pending")
@Getter
@NoArgsConstructor
@AllArgsConstructor
public class FirebaseStatusSyncEntity {
    @Id
    private UUID id;

    @Column(name = "uid", nullable = false)
    private String uid;

    @Column(name = "desired_disabled", nullable = false)
    private Boolean desiredDisabled;

    @Column(name = "failure_reason")
    private String failureReason;

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    public static FirebaseStatusSyncEntity pending(String uid, boolean desiredDisabled, String reason) {
        return new FirebaseStatusSyncEntity(UUID.randomUUID(), uid, desiredDisabled, reason, null);
    }
}
