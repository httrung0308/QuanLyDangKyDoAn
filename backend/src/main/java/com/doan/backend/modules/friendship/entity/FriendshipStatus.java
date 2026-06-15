package com.doan.backend.modules.friendship.entity;

/** DB-level allowed values for {@code friendships.status}. */
public final class FriendshipStatus {

    public static final String PENDING  = "pending";
    public static final String ACCEPTED = "accepted";
    public static final String REJECTED = "rejected";

    private FriendshipStatus() {
    }
}
