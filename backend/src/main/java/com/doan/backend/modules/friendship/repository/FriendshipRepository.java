package com.doan.backend.modules.friendship.repository;

import com.doan.backend.modules.friendship.entity.FriendshipEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface FriendshipRepository extends JpaRepository<FriendshipEntity, UUID> {

    @Query("SELECT f FROM FriendshipEntity f " +
           "WHERE (f.senderId = :uidA AND f.receiverId = :uidB) " +
           "   OR (f.senderId = :uidB AND f.receiverId = :uidA)")
    Optional<FriendshipEntity> findBetween(@Param("uidA") String uidA, @Param("uidB") String uidB);

    @Query("SELECT f FROM FriendshipEntity f " +
           "WHERE (f.senderId = :uid OR f.receiverId = :uid) AND f.status = :status " +
           "ORDER BY f.createdAt DESC")
    List<FriendshipEntity> findByUserIdAndStatus(@Param("uid") String uid, @Param("status") String status);

    @Query("SELECT f FROM FriendshipEntity f " +
           "WHERE f.senderId = :uid OR f.receiverId = :uid " +
           "ORDER BY f.createdAt DESC")
    List<FriendshipEntity> findByUserId(@Param("uid") String uid);

    @Query("SELECT f FROM FriendshipEntity f WHERE f.receiverId = :uid AND f.status = 'pending' " +
           "ORDER BY f.createdAt DESC")
    List<FriendshipEntity> findPendingReceived(@Param("uid") String uid);

    @Query("SELECT f FROM FriendshipEntity f WHERE f.senderId = :uid AND f.status = 'pending' " +
           "ORDER BY f.createdAt DESC")
    List<FriendshipEntity> findPendingSent(@Param("uid") String uid);
}
