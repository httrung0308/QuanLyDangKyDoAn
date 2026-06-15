package com.doan.backend.modules.topic.event;

import lombok.Getter;
import org.springframework.context.ApplicationEvent;

import java.util.UUID;

@Getter
public class TopicApprovedEvent extends ApplicationEvent {

    private final UUID topicId;
    private final String title;
    private final String proposedBy;
    private final UUID proposingGroupId;
    private final String approvedBy;

    public TopicApprovedEvent(Object source, UUID topicId, String title,
                              String proposedBy, UUID proposingGroupId, String approvedBy) {
        super(source);
        this.topicId = topicId;
        this.title = title;
        this.proposedBy = proposedBy;
        this.proposingGroupId = proposingGroupId;
        this.approvedBy = approvedBy;
    }
}
