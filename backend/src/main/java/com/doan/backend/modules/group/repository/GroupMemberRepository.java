package com.doan.backend.modules.group.repository;

import com.doan.backend.modules.group.entity.GroupMemberEntity;
import com.doan.backend.modules.group.entity.GroupMemberId;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface GroupMemberRepository extends JpaRepository<GroupMemberEntity, GroupMemberId> {

    List<GroupMemberEntity> findByGroupId(UUID groupId);

    @Query("SELECT COUNT(m) FROM GroupMemberEntity m WHERE m.groupId = :groupId")
    int countByGroupId(@Param("groupId") UUID groupId);

    @Query("SELECT CASE WHEN COUNT(m) > 0 THEN true ELSE false END " +
           "FROM GroupMemberEntity m WHERE m.groupId = :groupId AND m.userId = :userId")
    boolean existsByGroupIdAndUserId(@Param("groupId") UUID groupId, @Param("userId") String userId);

    @Query("SELECT gm.userId FROM GroupMemberEntity gm WHERE gm.groupId = :groupId AND gm.userId IN :userIds")
    List<String> findUserIdsInGroup(@Param("groupId") UUID groupId, @Param("userIds") List<String> userIds);

    Optional<GroupMemberEntity> findByGroupIdAndUserId(UUID groupId, String userId);

    @Query("SELECT m FROM GroupMemberEntity m WHERE m.groupId = :groupId ORDER BY m.joinedAt ASC")
    List<GroupMemberEntity> findByGroupIdOrderByJoinedAtAsc(@Param("groupId") UUID groupId);

    @Query("SELECT m FROM GroupMemberEntity m WHERE m.groupId IN :groupIds ORDER BY m.joinedAt ASC")
    List<GroupMemberEntity> findByGroupIdInOrderByJoinedAtAsc(@Param("groupIds") List<UUID> groupIds);

    void deleteByGroupIdAndUserId(UUID groupId, String userId);
}
