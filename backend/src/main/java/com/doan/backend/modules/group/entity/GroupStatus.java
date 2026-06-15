package com.doan.backend.modules.group.entity;

/** DB-level allowed values for {@code groups.status}. */
public final class GroupStatus {

    public static final String FORMING    = "forming";
    public static final String REGISTERED = "registered";
    public static final String COMPLETED  = "completed";
    public static final String ARCHIVED   = "archived";

    private GroupStatus() {
    }
}
