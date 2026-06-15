package com.doan.backend.modules.registration.event;

import lombok.Getter;
import org.springframework.context.ApplicationEvent;

import java.util.UUID;

@Getter
public class RegistrationApprovedEvent extends ApplicationEvent {

    private final UUID registrationId;
    private final UUID groupId;
    private final UUID topicId;
    private final String leaderId;
    private final String lecturerId;

    public RegistrationApprovedEvent(Object source, UUID registrationId, UUID groupId,
                                     UUID topicId, String leaderId, String lecturerId) {
        super(source);
        this.registrationId = registrationId;
        this.groupId = groupId;
        this.topicId = topicId;
        this.leaderId = leaderId;
        this.lecturerId = lecturerId;
    }
}
