package com.doan.backend.modules.user.entity;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.enums.RoleConverter;
import jakarta.persistence.Column;
import jakarta.persistence.Convert;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

/**
 * Module-private by convention: only repository/mapper/service within
 * {@code modules.user} may reference this entity. Other modules MUST consume
 * user data through {@code UserService} DTOs — do not import this class.
 */
@Entity
@Table(name = "users")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class UserEntity {

    /** Firebase uid; shared with Spring SecurityContext principal id. */
    @Id
    @Column(name = "id", nullable = false, updatable = false)
    private String id;

    @Column(name = "email", nullable = false, unique = true)
    private String email;

    @Column(name = "display_name")
    private String displayName;

    @Convert(converter = RoleConverter.class)
    @Column(name = "role", nullable = false)
    private Role role;

    @Column(name = "mssv", unique = true)
    private String mssv;

    @Column(name = "dob")
    private LocalDate dob;

    @Column(name = "faculty")
    private String faculty;

    @Column(name = "class_name")
    private String className;

    @Column(name = "academic_year")
    private String academicYear;

    @Column(name = "phone")
    private String phone;

    @Column(name = "avatar_url")
    private String avatarUrl;

    @Column(name = "is_active", nullable = false)
    private Boolean isActive;

    /** Lecturer first-login forced password change (admin creates lecturer with temp password). */
    @Column(name = "must_change_password", nullable = false)
    private Boolean mustChangePassword;

    @Column(name = "fcm_token")
    private String fcmToken;

    @Column(name = "is_roster", nullable = false)
    @Builder.Default
    private Boolean isRoster = false;

    /** Course this roster student is associated with (null for non-roster or multi-course students). */
    @Column(name = "course_id")
    private UUID courseId;

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;
}
