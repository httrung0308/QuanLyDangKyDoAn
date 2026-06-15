package com.doan.backend.modules.course.entity;

/** DB-level allowed values for {@code courses.status}. Mirrors V2 CHECK constraint. */
public final class CourseStatus {

    public static final String ACTIVE = "active";
    public static final String ARCHIVED = "archived";

    private CourseStatus() {
    }
}
