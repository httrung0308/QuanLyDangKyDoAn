package com.doan.backend.modules.topic.event;

import lombok.Getter;
import org.springframework.context.ApplicationEvent;

import java.util.Set;
import java.util.UUID;

@Getter
public class TopicDeletedEvent extends ApplicationEvent {

    private final UUID topicId;
    private final String title;
    private final String deletedBy;
    private final String reason;
    private final Set<String> recipientIds;

    public TopicDeletedEvent(Object source, UUID topicId, String title, String deletedBy,
                             String reason, Set<String> recipientIds) {
        super(source);
        this.topicId = topicId;
        this.title = title;
        this.deletedBy = deletedBy;
        this.reason = reason;
        this.recipientIds = recipientIds;
    }
}
