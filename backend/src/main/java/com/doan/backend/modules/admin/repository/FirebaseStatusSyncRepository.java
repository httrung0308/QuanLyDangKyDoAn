package com.doan.backend.modules.admin.repository;

import com.doan.backend.modules.admin.entity.FirebaseStatusSyncEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.UUID;
import java.util.List;

@Repository
public interface FirebaseStatusSyncRepository extends JpaRepository<FirebaseStatusSyncEntity, UUID> {
    List<FirebaseStatusSyncEntity> findTop100ByOrderByCreatedAtAsc();
}
