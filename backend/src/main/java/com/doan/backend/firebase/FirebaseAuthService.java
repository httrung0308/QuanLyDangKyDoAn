package com.doan.backend.firebase;

import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseAuthException;
import com.google.firebase.auth.FirebaseToken;
import com.google.firebase.auth.UserRecord;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class FirebaseAuthService {

    private final FirebaseAuth firebaseAuth;

    public FirebaseToken verifyIdToken(String idToken) {
        try {
            return firebaseAuth.verifyIdToken(idToken);
        } catch (FirebaseAuthException e) {
            // "id-token-expired" maps to expired; rest treated as invalid.
            ErrorCode code = "id-token-expired".equals(e.getAuthErrorCode() == null ? null : e.getAuthErrorCode().name().toLowerCase())
                    ? ErrorCode.FIREBASE_TOKEN_EXPIRED
                    : ErrorCode.FIREBASE_TOKEN_INVALID;
            throw new AppException(code, e.getMessage(), e);
        }
    }

    public UserRecord getUser(String uid) {
        try {
            return firebaseAuth.getUser(uid);
        } catch (FirebaseAuthException e) {
            throw new AppException(ErrorCode.RESOURCE_NOT_FOUND, "Firebase user not found: " + uid, e);
        }
    }

    /**
     * Set custom claim {role: roleValue} on a Firebase user.
     * Best-effort: logs WARN on failure and does NOT throw — callers must NOT
     * rollback DB state on failure. Per Phase 02 policy, user can retry register
     * (idempotent upsert) to re-sync the claim.
     */
    public void setRoleClaim(String uid, String roleValue) {
        try {
            firebaseAuth.setCustomUserClaims(uid, Map.of("role", roleValue));
            log.info("Set custom claim role={} for uid={}", roleValue, uid);
        } catch (FirebaseAuthException e) {
            log.warn("setCustomUserClaims failed for uid={}: {}", uid, e.getMessage());
        }
    }

    /** Admin-only: force-set role claim. Throws on failure. */
    public void forceSetRoleClaim(String uid, String role) {
        try {
            firebaseAuth.setCustomUserClaims(uid, Map.of("role", role));
            log.info("Admin force-set role={} for uid={}", role, uid);
        } catch (FirebaseAuthException e) {
            throw new AppException(ErrorCode.FIREBASE_INIT_FAILED,
                    "Failed to set role claim for uid=" + uid + ": " + e.getMessage(), e);
        }
    }
}
