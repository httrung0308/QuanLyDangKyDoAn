package com.doan.backend.modules.joinrequest.event;

import com.doan.backend.modules.joinrequest.entity.JoinRequestEntity;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Component;

@Slf4j
@Component
@RequiredArgsConstructor
public class JoinRequestEventPublisher {

    private final ApplicationEventPublisher eventPublisher;

    public void publishApproved(JoinRequestEntity entity, String leaderId) {
        eventPublisher.publishEvent(new JoinRequestApprovedEvent(
                this, entity.getId(), entity.getGroupId(), entity.getUserId(), leaderId));
        log.debug("Published JoinRequestApprovedEvent id={}", entity.getId());
    }

    public void publishRejected(JoinRequestEntity entity, String leaderId) {
        eventPublisher.publishEvent(new JoinRequestRejectedEvent(
                this, entity.getId(), entity.getGroupId(), entity.getUserId(), leaderId));
        log.debug("Published JoinRequestRejectedEvent id={}", entity.getId());
    }
}
