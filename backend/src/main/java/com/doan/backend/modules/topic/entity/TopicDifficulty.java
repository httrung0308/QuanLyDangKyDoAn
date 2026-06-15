package com.doan.backend.modules.topic.entity;

/** DB-level allowed values for {@code topics.difficulty}. Mirrors V2 CHECK constraint. */
public final class TopicDifficulty {

    public static final String EASY = "easy";
    public static final String MEDIUM = "medium";
    public static final String HARD = "hard";

    private TopicDifficulty() {
    }

    public static boolean isValid(String value) {
        return EASY.equals(value) || MEDIUM.equals(value) || HARD.equals(value);
    }
}
