package com.doan.backend.modules.group.repository;

import com.doan.backend.modules.group.entity.GroupEntity;
import jakarta.persistence.LockModeType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface GroupRepository extends JpaRepository<GroupEntity, UUID> {

    @Query("SELECT g FROM GroupEntity g JOIN g.members m WHERE m.userId = :userId")
    List<GroupEntity> findByMemberId(@Param("userId") String userId);

    @Query("SELECT g FROM GroupEntity g JOIN g.members m WHERE m.userId = :userId AND g.courseId = :courseId")
    Optional<GroupEntity> findByMemberIdAndCourseId(@Param("userId") String userId, @Param("courseId") UUID courseId);

    boolean existsByCourseIdAndInviteCode(UUID courseId, String inviteCode);

    boolean existsByInviteCode(String inviteCode);

    @Query("SELECT CASE WHEN COUNT(g) > 0 THEN true ELSE false END " +
           "FROM GroupEntity g JOIN g.members m " +
           "WHERE m.userId = :userId AND g.courseId = :courseId")
    boolean existsMembershipInCourse(@Param("userId") String userId, @Param("courseId") UUID courseId);

    @Query("SELECT g FROM GroupEntity g JOIN FETCH g.members WHERE g.id = :id")
    Optional<GroupEntity> findByIdWithMembers(@Param("id") UUID id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT g FROM GroupEntity g WHERE g.id = :id")
    Optional<GroupEntity> findByIdWithLock(@Param("id") UUID id);

    @Query("SELECT COUNT(g) FROM GroupEntity g WHERE g.status = :status")
    long countByStatus(@Param("status") String status);

    List<GroupEntity> findByLeaderId(String leaderId);

    List<GroupEntity> findByCourseId(UUID courseId);

    Page<GroupEntity> findByCourseId(UUID courseId, Pageable pageable);

    List<GroupEntity> findByCourseIdIn(List<UUID> courseIds);

    @Query("SELECT g.status, COUNT(g) FROM GroupEntity g WHERE g.courseId IN :courseIds GROUP BY g.status")
    List<Object[]> countStatusByCourseIds(@Param("courseIds") List<UUID> courseIds);

    @Query("""
            SELECT g.courseId, g.status, COUNT(g) FROM GroupEntity g
            WHERE g.courseId IN :courseIds
            GROUP BY g.courseId, g.status
            """)
    List<Object[]> countStatusByCourseIdsGrouped(@Param("courseIds") List<UUID> courseIds);

    Optional<GroupEntity> findByInviteCode(String inviteCode);

    @Query("SELECT g FROM GroupEntity g WHERE g.courseId = :courseId AND g.status = :status")
    List<GroupEntity> findByCourseIdAndStatus(@Param("courseId") UUID courseId, @Param("status") String status);

    // BC-5: batch count for getMyGroups — avoids N queries
    @Query("SELECT m.groupId, COUNT(m) FROM GroupMemberEntity m WHERE m.groupId IN :groupIds GROUP BY m.groupId")
    List<Object[]> countMembersBatch(@Param("groupIds") List<UUID> groupIds);
}
