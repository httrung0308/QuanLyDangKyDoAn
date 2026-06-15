package com.doan.backend.modules.registration.event;

import com.doan.backend.modules.registration.entity.RegistrationEntity;
import com.doan.backend.modules.topic.entity.TopicEntity;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Component;

@Slf4j
@Component
@RequiredArgsConstructor
public class RegistrationEventPublisher {

    private final ApplicationEventPublisher eventPublisher;

    public void publishApproved(RegistrationEntity registration, TopicEntity topic,
                                String leaderId, String lecturerId) {
        RegistrationApprovedEvent event = new RegistrationApprovedEvent(
                this,
                registration.getId(),
                registration.getGroupId(),
                registration.getTopicId(),
                leaderId,
                lecturerId
        );
        eventPublisher.publishEvent(event);
        log.debug("Published RegistrationApprovedEvent for registration {}", registration.getId());
    }

    public void publishRejected(RegistrationEntity registration, String leaderId,
                                String lecturerId, String reason) {
        RegistrationRejectedEvent event = new RegistrationRejectedEvent(
                this,
                registration.getId(),
                registration.getGroupId(),
                registration.getTopicId(),
                leaderId,
                lecturerId,
                reason
        );
        eventPublisher.publishEvent(event);
        log.debug("Published RegistrationRejectedEvent for registration {}", registration.getId());
    }
}
