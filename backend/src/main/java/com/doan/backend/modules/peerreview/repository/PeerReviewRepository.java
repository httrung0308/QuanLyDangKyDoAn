package com.doan.backend.modules.peerreview.repository;

import com.doan.backend.modules.peerreview.entity.PeerReviewEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

@Repository
public interface PeerReviewRepository extends JpaRepository<PeerReviewEntity, UUID> {

    @Query("SELECT r FROM PeerReviewEntity r WHERE r.groupId = :groupId ORDER BY r.createdAt DESC")
    List<PeerReviewEntity> findByGroupId(@Param("groupId") UUID groupId);

    @Query("SELECT r FROM PeerReviewEntity r WHERE r.groupId = :groupId AND r.revieweeId = :revieweeId ORDER BY r.createdAt DESC")
    List<PeerReviewEntity> findByGroupIdAndRevieweeId(@Param("groupId") UUID groupId,
                                                     @Param("revieweeId") String revieweeId);

    @Query("SELECT r FROM PeerReviewEntity r WHERE r.groupId = :groupId AND r.reviewerId = :reviewerId ORDER BY r.createdAt DESC")
    List<PeerReviewEntity> findByGroupIdAndReviewerId(@Param("groupId") UUID groupId,
                                                      @Param("reviewerId") String reviewerId);

    @Query("SELECT r FROM PeerReviewEntity r WHERE r.revieweeId = :revieweeId ORDER BY r.createdAt DESC")
    List<PeerReviewEntity> findByRevieweeId(@Param("revieweeId") String revieweeId);

    @Query("SELECT r.revieweeId FROM PeerReviewEntity r WHERE r.groupId = :groupId AND r.reviewerId = :reviewerId")
    List<String> findRevieweeIdsByGroupIdAndReviewerId(@Param("groupId") UUID groupId,
                                                       @Param("reviewerId") String reviewerId);

    Page<PeerReviewEntity> findByRevieweeId(String revieweeId, Pageable pageable);

    boolean existsByGroupIdAndReviewerIdAndRevieweeId(UUID groupId, String reviewerId, String revieweeId);

    boolean existsByGroupIdAndReviewerId(UUID groupId, String reviewerId);

    int countByGroupIdAndReviewerId(UUID groupId, String reviewerId);
}
