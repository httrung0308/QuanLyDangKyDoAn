package com.doan.backend.modules.user.service.impl;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.firebase.FirebaseAuthService;
import com.doan.backend.modules.user.dto.request.RegisterUserRequest;
import com.doan.backend.modules.user.dto.request.UpdateUserRequest;
import com.doan.backend.modules.user.dto.response.UserResponse;
import com.doan.backend.modules.user.dto.response.UserSummaryResponse;
import com.doan.backend.modules.user.entity.UserEntity;
import com.doan.backend.modules.user.mapper.UserMapper;
import com.doan.backend.modules.user.repository.UserRepository;
import com.doan.backend.modules.user.service.UserService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class UserServiceImpl implements UserService {

    private final UserRepository userRepository;
    private final UserMapper userMapper;
    private final FirebaseAuthService firebaseAuthService;

    @Override
    @Transactional(readOnly = true)
    public UserResponse getByUid(String uid) {
        UserEntity entity = userRepository.findById(uid)
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_FOUND));
        return userMapper.toResponse(entity);
    }

    @Override
    @Transactional(readOnly = true)
    public UserSummaryResponse findSummaryByUid(String uid) {
        return userRepository.findById(uid).map(userMapper::toSummary).orElse(null);
    }

    @Override
    @Transactional(readOnly = true)
    public Map<String, UserSummaryResponse> getUserSummaries(List<String> uids) {
        if (uids == null || uids.isEmpty()) {
            return Map.of();
        }
        List<String> existingIds = userRepository.findExistingIds(uids);
        if (existingIds.isEmpty()) {
            return Map.of();
        }
        return userRepository.findAllById(existingIds).stream()
                .map(userMapper::toSummary)
                .collect(java.util.stream.Collectors.toMap(UserSummaryResponse::getId, s -> s));
    }

    @Override
    @Transactional(readOnly = true)
    public Map<String, UserResponse> getStudentsByMssv(List<String> mssvList) {
        if (mssvList == null || mssvList.isEmpty()) {
            return Map.of();
        }
        List<String> normalized = mssvList.stream()
                .filter(mssv -> mssv != null && !mssv.isBlank())
                .map(String::trim)
                .distinct()
                .toList();
        if (normalized.isEmpty()) {
            return Map.of();
        }
        return userRepository.findByRoleAndMssvIn(Role.STUDENT, normalized).stream()
                .map(userMapper::toResponse)
                .filter(user -> user.getMssv() != null && !user.getMssv().isBlank())
                .collect(java.util.stream.Collectors.toMap(UserResponse::getMssv, user -> user));
    }

    @Override
    @Transactional
    public UserResponse registerStudent(String uid, String email, RegisterUserRequest request) {
        Optional<UserEntity> existing = userRepository.findById(uid);

        if (existing.isPresent()) {
            UserEntity entity = existing.get();
            // Lecturer/admin already owns this uid — block student self-register overwrite.
            if (entity.getRole() != Role.STUDENT) {
                throw new AppException(ErrorCode.ROLE_CONFLICT);
            }
            // Idempotent upsert: safe to call register twice for the same student uid.
            userMapper.updateEntityFromRegister(entity, request);
            UserEntity saved = userRepository.save(entity);
            // Re-assert claim in case it was lost (best-effort — never rolls back DB).
            firebaseAuthService.setRoleClaim(uid, Role.STUDENT.claimValue());
            return userMapper.toResponse(saved);
        }

        // First-time registration — enforce MSSV uniqueness.
        if (userRepository.existsByMssv(request.getMssv())) {
            throw new AppException(ErrorCode.MSSV_ALREADY_EXISTS);
        }

        UserEntity entity = userMapper.toEntity(request);
        entity.setId(uid);
        entity.setEmail(email);
        entity.setRole(Role.STUDENT);   // hard-coded server-side; NEVER trust client
        entity.setIsActive(true);
        entity.setMustChangePassword(false); // student self-register: never forced

        UserEntity saved = userRepository.save(entity);
        // Orphan policy: if claim set fails, we log WARN but do NOT roll back — user
        // can retry register (idempotent upsert) to re-sync the claim.
        firebaseAuthService.setRoleClaim(uid, Role.STUDENT.claimValue());
        return userMapper.toResponse(saved);
    }

    @Override
    @Transactional
    public UserResponse updateMe(String uid, UpdateUserRequest request) {
        UserEntity entity = userRepository.findById(uid)
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_FOUND));
        userMapper.updateEntity(entity, request);
        return userMapper.toResponse(userRepository.save(entity));
    }

    @Override
    @Transactional
    public UserResponse markPasswordChanged(String uid) {
        UserEntity entity = userRepository.findById(uid)
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_FOUND));
        entity.setMustChangePassword(false);
        return userMapper.toResponse(userRepository.save(entity));
    }

    @Override
    @Transactional
    public void updateFcmToken(String uid, String fcmToken) {
        UserEntity entity = userRepository.findById(uid)
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_FOUND));
        entity.setFcmToken(fcmToken);
        userRepository.save(entity);
    }

    @Override
    @Transactional(readOnly = true)
    public Page<UserSummaryResponse> list(Role role, Pageable pageable) {
        Page<UserEntity> page = role == null
                ? userRepository.findAll(pageable)
                : userRepository.findByRole(role, pageable);
        return page.map(userMapper::toSummary);
    }

    @Override
    @Transactional(readOnly = true)
    public boolean isLecturer(String uid) {
        return userRepository.findById(uid)
                .filter(u -> Boolean.TRUE.equals(u.getIsActive()))
                .map(u -> u.getRole() == Role.LECTURER)
                .orElse(false);
    }

    @Override
    @Transactional(readOnly = true)
    public Optional<String> getFcmToken(String uid) {
        return userRepository.findById(uid)
                .map(UserEntity::getFcmToken)
                .filter(t -> t != null && !t.isBlank());
    }

    @Override
    @Transactional
    public UserResponse setActive(String uid, boolean active) {
        UserEntity entity = userRepository.findById(uid)
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_FOUND));
        entity.setIsActive(active);
        return userMapper.toResponse(userRepository.save(entity));
    }

    @Override
    @Transactional(readOnly = true)
    public Page<UserSummaryResponse> search(Role role, String keyword, Pageable pageable) {
        String kw = keyword == null ? "" : keyword.trim();
        return userRepository.search(role, kw, pageable).map(userMapper::toSummary);
    }

    @Override
    @Transactional(readOnly = true)
    public Page<UserSummaryResponse> searchActiveUsers(String keyword, String excludeUid, Pageable pageable) {
        String kw = keyword == null ? "" : keyword.trim();
        if (kw.length() < 2) {
            throw new AppException(ErrorCode.VALIDATION_FAILED, "Search query must contain at least 2 characters");
        }
        return userRepository.searchActiveUsers(kw, excludeUid, pageable)
                .map(userMapper::toSummary)
                .map(summary -> {
                    summary.setIsActive(null);
                    return summary;
                });
    }

    @Override
    @Transactional
    public UserResponse createLecturerRecord(String uid, String email, String fullName, String faculty) {
        if (userRepository.existsById(uid)) {
            throw new AppException(ErrorCode.USER_ALREADY_EXISTS);
        }
        if (userRepository.existsByEmail(email)) {
            throw new AppException(ErrorCode.USER_ALREADY_EXISTS, "Email is already registered locally");
        }
        UserEntity entity = UserEntity.builder()
                .id(uid)
                .email(email)
                .displayName(fullName)
                .role(Role.LECTURER)
                .faculty(faculty)
                .isActive(true)
                .mustChangePassword(true)
                .build();
        return userMapper.toResponse(userRepository.save(entity));
    }

    @Override
    @Transactional
    public boolean upsertStudentRoster(String email, String mssv, String fullName, String className, UUID courseId) {
        Optional<UserEntity> byMssv = userRepository.findByMssv(mssv);
        if (byMssv.isPresent()) {
            UserEntity e = byMssv.get();
            if (fullName != null && !fullName.isBlank()) e.setDisplayName(fullName);
            if (className != null && !className.isBlank()) e.setClassName(className);
            if (courseId != null) e.setCourseId(courseId);
            userRepository.save(e);
            return false;
        }
        Optional<UserEntity> byEmail = userRepository.findByEmail(email);
        if (byEmail.isPresent()) {
            UserEntity e = byEmail.get();
            if (e.getMssv() == null || e.getMssv().isBlank()) e.setMssv(mssv);
            if (fullName != null && !fullName.isBlank()) e.setDisplayName(fullName);
            if (className != null && !className.isBlank()) e.setClassName(className);
            if (courseId != null) e.setCourseId(courseId);
            userRepository.save(e);
            return false;
        }
        UserEntity entity = UserEntity.builder()
                .id(UUID.randomUUID().toString())
                .email(email)
                .displayName(fullName)
                .mssv(mssv)
                .className(className)
                .courseId(courseId)
                .role(Role.STUDENT)
                .isActive(false)
                .mustChangePassword(false)
                .isRoster(true)
                .build();
        userRepository.save(entity);
        return true;
    }
}
