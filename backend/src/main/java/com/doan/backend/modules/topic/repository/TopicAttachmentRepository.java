package com.doan.backend.modules.topic.repository;

import com.doan.backend.modules.topic.entity.TopicAttachmentEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface TopicAttachmentRepository extends JpaRepository<TopicAttachmentEntity, UUID> {

    List<TopicAttachmentEntity> findByTopicId(UUID topicId);
}
