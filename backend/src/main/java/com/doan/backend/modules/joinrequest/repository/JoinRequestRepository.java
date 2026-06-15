package com.doan.backend.modules.joinrequest.repository;

import com.doan.backend.modules.joinrequest.entity.JoinRequestEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface JoinRequestRepository extends JpaRepository<JoinRequestEntity, UUID> {

    List<JoinRequestEntity> findByGroupIdAndStatus(UUID groupId, String status);

    @Query("SELECT jr FROM JoinRequestEntity jr WHERE jr.groupId = :groupId AND jr.userId = :userId AND jr.status = 'pending'")
    Optional<JoinRequestEntity> findPendingByGroupIdAndUserId(@Param("groupId") UUID groupId, @Param("userId") String userId);

    boolean existsByGroupIdAndUserIdAndStatus(UUID groupId, String userId, String status);

    @Query("SELECT jr FROM JoinRequestEntity jr WHERE jr.groupId = :groupId AND jr.status = 'pending'")
    List<JoinRequestEntity> findPendingByGroupId(@Param("groupId") UUID groupId);
}
