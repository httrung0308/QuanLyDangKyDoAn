package com.doan.backend.modules.joinrequest.entity;

/** DB-level allowed values for {@code join_requests.status}. */
public final class JoinRequestStatus {

    public static final String PENDING  = "pending";
    public static final String APPROVED = "approved";
    public static final String REJECTED  = "rejected";

    private JoinRequestStatus() {
    }
}
