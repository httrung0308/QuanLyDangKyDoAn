package com.doan.backend.modules.topic.repository;

import com.doan.backend.modules.topic.entity.TopicEntity;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import jakarta.persistence.LockModeType;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface TopicRepository extends JpaRepository<TopicEntity, UUID> {

    @Query(value = """
            SELECT t FROM TopicEntity t
            LEFT JOIN GroupEntity g ON g.id = t.proposingGroupId
            WHERE t.courseId = :courseId
              AND (:status IS NULL OR t.status = :status)
              AND (:isCustom IS NULL OR t.isCustom = :isCustom)
              AND (:hasCapacity IS NULL
                    OR (:hasCapacity = true AND t.currentGroups < t.maxGroups)
                    OR (:hasCapacity = false AND t.currentGroups >= t.maxGroups))
              AND (:proposer IS NULL OR LOWER(g.name) LIKE LOWER(CONCAT('%', :proposer, '%')))
            """, countQuery = """
            SELECT COUNT(t) FROM TopicEntity t
            LEFT JOIN GroupEntity g ON g.id = t.proposingGroupId
            WHERE t.courseId = :courseId
              AND (:status IS NULL OR t.status = :status)
              AND (:isCustom IS NULL OR t.isCustom = :isCustom)
              AND (:hasCapacity IS NULL
                    OR (:hasCapacity = true AND t.currentGroups < t.maxGroups)
                    OR (:hasCapacity = false AND t.currentGroups >= t.maxGroups))
              AND (:proposer IS NULL OR LOWER(g.name) LIKE LOWER(CONCAT('%', :proposer, '%')))
            """)
    Page<TopicEntity> searchCourseTopics(@Param("courseId") UUID courseId,
                                         @Param("status") String status,
                                         @Param("isCustom") Boolean isCustom,
                                         @Param("hasCapacity") Boolean hasCapacity,
                                         @Param("proposer") String proposer,
                                         Pageable pageable);

    @Query(value = """
            SELECT t FROM TopicEntity t
            WHERE t.courseId = :courseId
              AND (:status IS NULL OR t.status = :status)
              AND (:isCustom IS NULL OR t.isCustom = :isCustom)
              AND (:hasCapacity IS NULL
                    OR (:hasCapacity = true AND t.currentGroups < t.maxGroups)
                    OR (:hasCapacity = false AND t.currentGroups >= t.maxGroups))
            """, countQuery = """
            SELECT COUNT(t) FROM TopicEntity t
            WHERE t.courseId = :courseId
              AND (:status IS NULL OR t.status = :status)
              AND (:isCustom IS NULL OR t.isCustom = :isCustom)
              AND (:hasCapacity IS NULL
                    OR (:hasCapacity = true AND t.currentGroups < t.maxGroups)
                    OR (:hasCapacity = false AND t.currentGroups >= t.maxGroups))
            """)
    Page<TopicEntity> searchCourseTopicsWithoutProposer(@Param("courseId") UUID courseId,
                                                        @Param("status") String status,
                                                        @Param("isCustom") Boolean isCustom,
                                                        @Param("hasCapacity") Boolean hasCapacity,
                                                        Pageable pageable);

    /** Used by Phase 04 registration to validate capacity before reserving a slot. */
    @Query("""
            SELECT (COUNT(t) > 0) FROM TopicEntity t
            WHERE t.id = :id AND t.currentGroups < t.maxGroups AND t.status = 'approved'
            """)
    boolean existsWithCapacity(@Param("id") UUID id);

    /**
     * Pessimistic lock on topic row for atomic capacity reservation during registration approval.
     * Blocks other transactions until this one commits/rollbacks.
     */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT t FROM TopicEntity t WHERE t.id = :id")
    Optional<TopicEntity> findByIdWithLock(@Param("id") UUID id);

    @Query("SELECT COUNT(t) FROM TopicEntity t")
    long countTotal();

    List<TopicEntity> findAllByCourseId(UUID courseId);

    List<TopicEntity> findByCourseIdIn(List<UUID> courseIds);

    long countByCourseIdIn(List<UUID> courseIds);

    @Query("""
            SELECT COUNT(t) FROM TopicEntity t
            WHERE t.courseId IN :courseIds
              AND t.status = :status
              AND t.isCustom = true
            """)
    long countCustomByCourseIdsAndStatus(@Param("courseIds") List<UUID> courseIds, @Param("status") String status);

    @Query("SELECT t.status, COUNT(t) FROM TopicEntity t WHERE t.courseId IN :courseIds GROUP BY t.status")
    List<Object[]> countStatusByCourseIds(@Param("courseIds") List<UUID> courseIds);

    @Query("""
            SELECT t.courseId, t.status, COUNT(t) FROM TopicEntity t
            WHERE t.courseId IN :courseIds
            GROUP BY t.courseId, t.status
            """)
    List<Object[]> countStatusByCourseIdsGrouped(@Param("courseIds") List<UUID> courseIds);

    @Query("""
            SELECT t.courseId, COUNT(t) FROM TopicEntity t
            WHERE t.courseId IN :courseIds
              AND t.status = :status
              AND t.isCustom = true
            GROUP BY t.courseId
            """)
    List<Object[]> countCustomByCourseIdsAndStatusGrouped(
            @Param("courseIds") List<UUID> courseIds,
            @Param("status") String status);
}
