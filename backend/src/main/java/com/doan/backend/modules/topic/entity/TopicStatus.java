package com.doan.backend.modules.topic.entity;

/** DB-level allowed values for {@code topics.status}. Mirrors V2 CHECK constraint. */
public final class TopicStatus {

    public static final String APPROVED = "approved";
    public static final String PENDING = "pending";
    public static final String REJECTED = "rejected";

    private TopicStatus() {
    }
}
