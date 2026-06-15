package com.doan.backend.modules.joinrequest.event;

import lombok.Getter;
import org.springframework.context.ApplicationEvent;

import java.util.UUID;

@Getter
public class JoinRequestRejectedEvent extends ApplicationEvent {

    private final UUID joinRequestId;
    private final UUID groupId;
    private final String requesterId;
    private final String leaderId;

    public JoinRequestRejectedEvent(Object source, UUID joinRequestId, UUID groupId,
                                    String requesterId, String leaderId) {
        super(source);
        this.joinRequestId = joinRequestId;
        this.groupId = groupId;
        this.requesterId = requesterId;
        this.leaderId = leaderId;
    }
}
