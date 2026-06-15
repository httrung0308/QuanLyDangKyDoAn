package com.doan.backend.modules.topic.event;

import lombok.Getter;
import org.springframework.context.ApplicationEvent;

import java.util.UUID;

@Getter
public class TopicRejectedEvent extends ApplicationEvent {

    private final UUID topicId;
    private final String title;
    private final String proposedBy;
    private final String rejectedBy;
    private final String reason;

    public TopicRejectedEvent(Object source, UUID topicId, String title,
                              String proposedBy, String rejectedBy, String reason) {
        super(source);
        this.topicId = topicId;
        this.title = title;
        this.proposedBy = proposedBy;
        this.rejectedBy = rejectedBy;
        this.reason = reason;
    }
}
