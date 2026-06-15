package com.doan.backend.modules.registration.event;

import lombok.Getter;
import org.springframework.context.ApplicationEvent;

import java.util.UUID;

@Getter
public class RegistrationRejectedEvent extends ApplicationEvent {

    private final UUID registrationId;
    private final UUID groupId;
    private final UUID topicId;
    private final String leaderId;
    private final String lecturerId;
    private final String reason;

    public RegistrationRejectedEvent(Object source, UUID registrationId, UUID groupId,
                                     UUID topicId, String leaderId, String lecturerId,
                                     String reason) {
        super(source);
        this.registrationId = registrationId;
        this.groupId = groupId;
        this.topicId = topicId;
        this.leaderId = leaderId;
        this.lecturerId = lecturerId;
        this.reason = reason;
    }
}
