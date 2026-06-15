package com.doan.backend.modules.topic.service;

import com.doan.backend.modules.topic.dto.request.CreateTopicRequest;
import com.doan.backend.modules.topic.dto.request.UpdateTopicRequest;
import com.doan.backend.modules.topic.dto.response.TopicResponse;
import com.doan.backend.modules.topic.dto.response.TopicSummaryResponse;
import com.doan.backend.security.FirebaseUserPrincipal;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import java.util.UUID;

/** Public entry point for the topic module. */
public interface TopicService {

    Page<TopicSummaryResponse> listByCourse(UUID courseId, String status, Boolean isCustom,
                                            Boolean hasCapacity, String proposer,
                                            FirebaseUserPrincipal principal, Pageable pageable);

    TopicResponse get(UUID id);

    TopicResponse get(UUID id, FirebaseUserPrincipal principal);

    TopicResponse create(UUID courseId, CreateTopicRequest request, FirebaseUserPrincipal principal);

    TopicResponse update(UUID id, UpdateTopicRequest request, FirebaseUserPrincipal principal);

    TopicResponse approve(UUID id, FirebaseUserPrincipal principal);

    TopicResponse reject(UUID id, String reason, FirebaseUserPrincipal principal);

    void delete(UUID id, String cancellationReason, FirebaseUserPrincipal principal);

    /** Cross-module hook for Phase 04 registration capacity check. */
    boolean hasFreeCapacity(UUID topicId);
}
