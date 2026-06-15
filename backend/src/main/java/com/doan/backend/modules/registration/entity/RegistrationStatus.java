package com.doan.backend.modules.registration.entity;

/** DB-level allowed values for {@code registrations.status}. */
public final class RegistrationStatus {

    public static final String PENDING  = "pending";
    public static final String APPROVED = "approved";
    public static final String REJECTED = "rejected";
    public static final String CANCELLED = "cancelled";

    private RegistrationStatus() {
    }
}
