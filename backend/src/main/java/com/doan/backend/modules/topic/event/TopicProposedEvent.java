package com.doan.backend.modules.topic.event;

import lombok.Getter;
import org.springframework.context.ApplicationEvent;

import java.util.UUID;

@Getter
public class TopicProposedEvent extends ApplicationEvent {

    private final UUID topicId;
    private final UUID courseId;
    private final String title;
    private final String proposedBy;
    private final String lecturerId;

    public TopicProposedEvent(Object source, UUID topicId, UUID courseId, String title,
                              String proposedBy, String lecturerId) {
        super(source);
        this.topicId = topicId;
        this.courseId = courseId;
        this.title = title;
        this.proposedBy = proposedBy;
        this.lecturerId = lecturerId;
    }
}
