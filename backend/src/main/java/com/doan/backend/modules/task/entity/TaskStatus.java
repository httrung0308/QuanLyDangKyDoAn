package com.doan.backend.modules.task.entity;

import java.util.Set;

/** DB-level allowed values for {@code tasks.status}. */
public final class TaskStatus {

    public static final String TODO      = "todo";
    public static final String DOING     = "doing";
    public static final String DONE      = "done";
    public static final String CANCELLED = "cancelled";

    public static final Set<String> ALL = Set.of(TODO, DOING, DONE, CANCELLED);

    private TaskStatus() {
    }
}
