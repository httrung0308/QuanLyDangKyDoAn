package com.doan.backend.modules.topic.service;

import com.doan.backend.modules.topic.dto.request.CreateTopicAttachmentRequest;
import com.doan.backend.modules.topic.dto.response.TopicAttachmentResponse;
import com.doan.backend.security.FirebaseUserPrincipal;

import java.util.UUID;

public interface TopicAttachmentService {

    TopicAttachmentResponse create(UUID topicId, CreateTopicAttachmentRequest request, FirebaseUserPrincipal principal);

    void delete(UUID attachmentId, FirebaseUserPrincipal principal);
}
