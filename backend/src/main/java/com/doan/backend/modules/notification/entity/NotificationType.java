package com.doan.backend.modules.notification.entity;

public final class NotificationType {

    public static final String REGISTRATION_APPROVED = "REGISTRATION_APPROVED";
    public static final String REGISTRATION_REJECTED = "REGISTRATION_REJECTED";
    public static final String JOIN_REQUEST_APPROVED = "JOIN_REQUEST_APPROVED";
    public static final String JOIN_REQUEST_REJECTED = "JOIN_REQUEST_REJECTED";
    public static final String TASK_ASSIGNED = "TASK_ASSIGNED";
    public static final String TOPIC_PROPOSED = "TOPIC_PROPOSED";
    public static final String TOPIC_APPROVED = "TOPIC_APPROVED";
    public static final String TOPIC_REJECTED = "TOPIC_REJECTED";
    public static final String TOPIC_DELETED = "TOPIC_DELETED";
    public static final String FRIEND_REQUEST_RECEIVED = "FRIEND_REQUEST_RECEIVED";

    public static final String REF_REGISTRATION = "REGISTRATION";
    public static final String REF_GROUP = "GROUP";
    public static final String REF_JOIN_REQUEST = "JOIN_REQUEST";
    public static final String REF_TASK = "TASK";
    public static final String REF_TOPIC = "TOPIC";
    public static final String REF_FRIENDSHIP = "FRIENDSHIP";

    private NotificationType() {}
}
