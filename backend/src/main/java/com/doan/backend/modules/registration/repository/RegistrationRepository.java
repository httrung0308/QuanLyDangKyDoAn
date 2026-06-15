package com.doan.backend.modules.registration.repository;

import com.doan.backend.modules.registration.entity.RegistrationEntity;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface RegistrationRepository extends JpaRepository<RegistrationEntity, UUID> {

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT r FROM RegistrationEntity r WHERE r.id = :id")
    Optional<RegistrationEntity> findByIdWithLock(@Param("id") UUID id);

    @Query("SELECT r FROM RegistrationEntity r WHERE r.groupId = :groupId AND r.status IN ('pending', 'approved')")
    Optional<RegistrationEntity> findActiveByGroupId(@Param("groupId") UUID groupId);

    @Query("SELECT CASE WHEN COUNT(r) > 0 THEN true ELSE false END " +
           "FROM RegistrationEntity r WHERE r.groupId = :groupId AND r.status IN ('pending', 'approved')")
    boolean existsActiveByGroupId(@Param("groupId") UUID groupId);

    @Query("SELECT r FROM RegistrationEntity r WHERE r.topicId = :topicId AND r.status = 'pending'")
    List<RegistrationEntity> findPendingByTopicId(@Param("topicId") UUID topicId);

    @Query("SELECT r FROM RegistrationEntity r WHERE r.topicId = :topicId AND r.status IN :statuses")
    List<RegistrationEntity> findByTopicIdAndStatusIn(@Param("topicId") UUID topicId, @Param("statuses") List<String> statuses);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT r FROM RegistrationEntity r WHERE r.topicId = :topicId AND r.status IN :statuses")
    List<RegistrationEntity> findByTopicIdAndStatusInWithLock(@Param("topicId") UUID topicId, @Param("statuses") List<String> statuses);

    List<RegistrationEntity> findByTopicId(UUID topicId);

    @Query("SELECT r FROM RegistrationEntity r WHERE r.status = 'pending' AND r.courseId = :courseId")
    List<RegistrationEntity> findPendingByCourseId(@Param("courseId") UUID courseId);

    List<RegistrationEntity> findByCourseId(UUID courseId);

    List<RegistrationEntity> findByGroupIdOrderBySubmittedAtDesc(UUID groupId);

    List<RegistrationEntity> findByCourseIdIn(List<UUID> courseIds);

    List<RegistrationEntity> findByGroupIdInAndStatusIn(List<UUID> groupIds, List<String> statuses);

    @Query("SELECT r.status, COUNT(r) FROM RegistrationEntity r WHERE r.courseId IN :courseIds GROUP BY r.status")
    List<Object[]> countStatusByCourseIds(@Param("courseIds") List<UUID> courseIds);

    @Query("""
            SELECT r.courseId, r.status, COUNT(r) FROM RegistrationEntity r
            WHERE r.courseId IN :courseIds
            GROUP BY r.courseId, r.status
            """)
    List<Object[]> countStatusByCourseIdsGrouped(@Param("courseIds") List<UUID> courseIds);

    boolean existsByGroupIdAndStatusIn(UUID groupId, List<String> statuses);

    @Query("SELECT COUNT(r) FROM RegistrationEntity r WHERE r.status = 'pending'")
    long countPending();
}
