package com.doan.backend.modules.document.repository;

import com.doan.backend.modules.document.entity.GroupDocumentEntity;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.UUID;

public interface GroupDocumentRepository extends JpaRepository<GroupDocumentEntity, UUID> {

    List<GroupDocumentEntity> findByGroupIdOrderByCreatedAtDesc(UUID groupId);
}
