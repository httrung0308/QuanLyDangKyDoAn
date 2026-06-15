package com.doan.backend.modules.task.repository;

import com.doan.backend.modules.task.entity.TaskEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface TaskRepository extends JpaRepository<TaskEntity, UUID> {

    @Query("SELECT t FROM TaskEntity t WHERE t.groupId = :groupId ORDER BY t.createdAt DESC")
    List<TaskEntity> findByGroupId(@Param("groupId") UUID groupId);

    @Query("SELECT t FROM TaskEntity t WHERE t.groupId = :groupId AND t.status = :status ORDER BY t.createdAt DESC")
    List<TaskEntity> findByGroupIdAndStatus(@Param("groupId") UUID groupId, @Param("status") String status);
}
