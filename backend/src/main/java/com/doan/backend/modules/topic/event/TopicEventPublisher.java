package com.doan.backend.modules.topic.event;

import com.doan.backend.modules.topic.entity.TopicEntity;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Component;

import java.util.Set;

@Slf4j
@Component
@RequiredArgsConstructor
public class TopicEventPublisher {

    private final ApplicationEventPublisher eventPublisher;

    public void publishProposed(TopicEntity topic) {
        eventPublisher.publishEvent(new TopicProposedEvent(
                this, topic.getId(), topic.getCourseId(), topic.getTitle(),
                topic.getProposedBy(), topic.getLecturerId()));
        log.debug("Published TopicProposedEvent topic={}", topic.getId());
    }

    public void publishApproved(TopicEntity topic, String approvedBy) {
        eventPublisher.publishEvent(new TopicApprovedEvent(
                this, topic.getId(), topic.getTitle(), topic.getProposedBy(),
                topic.getProposingGroupId(), approvedBy));
        log.debug("Published TopicApprovedEvent topic={}", topic.getId());
    }

    public void publishRejected(TopicEntity topic, String rejectedBy, String reason) {
        eventPublisher.publishEvent(new TopicRejectedEvent(
                this, topic.getId(), topic.getTitle(), topic.getProposedBy(), rejectedBy, reason));
        log.debug("Published TopicRejectedEvent topic={}", topic.getId());
    }

    public void publishDeleted(TopicEntity topic, String deletedBy, String reason, Set<String> recipientIds) {
        eventPublisher.publishEvent(new TopicDeletedEvent(
                this, topic.getId(), topic.getTitle(), deletedBy, reason, recipientIds));
        log.debug("Published TopicDeletedEvent topic={} recipients={}", topic.getId(), recipientIds.size());
    }
}
