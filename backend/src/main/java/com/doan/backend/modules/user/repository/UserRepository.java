package com.doan.backend.modules.user.repository;

import com.doan.backend.common.enums.Role;
import com.doan.backend.modules.user.entity.UserEntity;
import jakarta.persistence.LockModeType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * Module-private by convention: only {@code modules.user} service layer should
 * reference this repository. Other modules must go through {@code UserService}.
 */
@Repository
public interface UserRepository extends JpaRepository<UserEntity, String> {

    Optional<UserEntity> findByEmail(String email);

    Optional<UserEntity> findByMssv(String mssv);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT u FROM UserEntity u WHERE u.id = :uid")
    Optional<UserEntity> findByIdForUpdate(@Param("uid") String uid);

    List<UserEntity> findByRoleAndMssvIn(Role role, List<String> mssvList);

    Page<UserEntity> findByRole(Role role, Pageable pageable);

    boolean existsByMssv(String mssv);

    boolean existsByEmail(String email);

    long countByRole(Role role);

    @Query("SELECT u.id FROM UserEntity u WHERE u.id IN :uids")
    List<String> findExistingIds(@Param("uids") List<String> uids);

    @Query("""
            SELECT u FROM UserEntity u
            WHERE (:role IS NULL OR u.role = :role)
              AND (:kw IS NULL OR :kw = ''
                   OR LOWER(u.displayName) LIKE LOWER(CONCAT('%', :kw, '%'))
                   OR LOWER(u.email)       LIKE LOWER(CONCAT('%', :kw, '%'))
                   OR LOWER(COALESCE(u.mssv, '')) LIKE LOWER(CONCAT('%', :kw, '%')))
            """)
    Page<UserEntity> search(@Param("role") Role role,
                            @Param("kw") String keyword,
                            Pageable pageable);

    @Query("""
            SELECT u FROM UserEntity u
            WHERE u.isActive = true
              AND u.id <> :excludeUid
              AND (:kw IS NULL OR :kw = ''
                   OR LOWER(u.displayName) LIKE LOWER(CONCAT('%', :kw, '%'))
                   OR LOWER(u.email)       LIKE LOWER(CONCAT('%', :kw, '%'))
                   OR LOWER(COALESCE(u.mssv, '')) LIKE LOWER(CONCAT('%', :kw, '%')))
            """)
    Page<UserEntity> searchActiveUsers(@Param("kw") String keyword,
                                       @Param("excludeUid") String excludeUid,
                                       Pageable pageable);
}
