package com.doan.backend.common.enums;

/**
 * User role enum.
 * Enum name is uppercase (Java convention); JSON serialization and DB storage
 * use lowercase via RoleConverter + Firebase custom claim "role" is also lowercase.
 */
public enum Role {
    STUDENT,
    LECTURER,
    ADMIN;

    /** Lowercase representation used for Firebase custom claims and DB storage. */
    public String claimValue() {
        return name().toLowerCase();
    }

    public static Role fromClaim(String value) {
        if (value == null) {
            return null;
        }
        return Role.valueOf(value.trim().toUpperCase());
    }
}
