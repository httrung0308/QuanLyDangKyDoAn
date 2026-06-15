package com.doan.backend.modules.task.entity;

import java.util.Set;

/** DB-level allowed values for {@code tasks.priority}. */
public final class TaskPriority {

    public static final String LOW    = "low";
    public static final String MEDIUM = "medium";
    public static final String HIGH   = "high";

    public static final Set<String> ALL = Set.of(LOW, MEDIUM, HIGH);

    private TaskPriority() {
    }
}
