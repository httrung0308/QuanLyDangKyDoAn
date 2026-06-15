package com.doan.backend.modules.friendship.event;

import lombok.Getter;
import org.springframework.context.ApplicationEvent;

import java.util.UUID;

@Getter
public class FriendRequestReceivedEvent extends ApplicationEvent {

    private final UUID friendshipId;
    private final String senderId;
    private final String receiverId;

    public FriendRequestReceivedEvent(Object source, UUID friendshipId, String senderId, String receiverId) {
        super(source);
        this.friendshipId = friendshipId;
        this.senderId = senderId;
        this.receiverId = receiverId;
    }
}
