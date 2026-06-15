package com.doan.backend.modules.user.service;

import com.doan.backend.common.enums.Role;
import com.doan.backend.modules.user.dto.request.RegisterUserRequest;
import com.doan.backend.modules.user.dto.request.UpdateUserRequest;
import com.doan.backend.modules.user.dto.response.UserResponse;
import com.doan.backend.modules.user.dto.response.UserSummaryResponse;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * Public entry point for the user module. Other modules must go through this
 * service — do not import repository/entity from outside the module.
 */
public interface UserService {

    UserResponse getByUid(String uid);

    /** Cross-module: lightweight projection; null-safe (returns null if not found). */
    UserSummaryResponse findSummaryByUid(String uid);

    /**
     * Cross-module: batch version of findSummaryByUid.
     * Returns a map of uid -> UserSummaryResponse for all uids that exist.
     * Missing users are simply absent from the map.
     */
    java.util.Map<String, UserSummaryResponse> getUserSummaries(java.util.List<String> uids);

    /** Cross-module: full student profiles keyed by MSSV, used for course roster views. */
    java.util.Map<String, UserResponse> getStudentsByMssv(java.util.List<String> mssvList);

    /**
     * Self-register flow for students. Hard-codes role=STUDENT regardless of
     * request content. Idempotent: calling twice with the same uid updates the
     * profile (upsert). Rejects with ROLE_CONFLICT if uid already has a
     * non-student role.
     */
    UserResponse registerStudent(String uid, String email, RegisterUserRequest request);

    UserResponse updateMe(String uid, UpdateUserRequest request);

    UserResponse markPasswordChanged(String uid);

    void updateFcmToken(String uid, String fcmToken);

    Page<UserSummaryResponse> list(Role role, Pageable pageable);

    /** Cross-module: returns true iff uid resolves to an active LECTURER user. */
    boolean isLecturer(String uid);

    /** Cross-module: FCM token for push send (Phase 06). Empty if user missing or no token. */
    Optional<String> getFcmToken(String uid);

    /** Admin: enable or disable a user account in Postgres; Firebase Auth side handled separately. */
    UserResponse setActive(String uid, boolean active);

    /** Admin: paginated user search by role + optional keyword (name/email/mssv). */
    Page<UserSummaryResponse> search(Role role, String keyword, Pageable pageable);

    /** Authenticated user search for friendship discovery. */
    Page<UserSummaryResponse> searchActiveUsers(String keyword, String excludeUid, Pageable pageable);

    /** Admin: create a LECTURER row in Postgres after Firebase Auth user is provisioned. */
    UserResponse createLecturerRecord(String uid, String email, String fullName, String faculty);

    /** Admin: bulk upsert a student roster row (role STUDENT, is_active=false until self-register). */
    boolean upsertStudentRoster(String email, String mssv, String fullName, String className, UUID courseId);
}
