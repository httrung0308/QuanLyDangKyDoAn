package com.doan.backend.modules.admin.service.impl;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.firebase.FirebaseAuthService;
import com.doan.backend.modules.admin.dto.request.CreateLecturerRequest;
import com.doan.backend.modules.admin.dto.response.CreateLecturerResponse;
import com.doan.backend.modules.admin.service.AdminLecturerService;
import com.doan.backend.modules.user.entity.UserEntity;
import com.doan.backend.modules.user.repository.UserRepository;
import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseAuthException;
import com.google.firebase.auth.UserRecord;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.security.SecureRandom;
import java.util.Map;
import java.util.concurrent.atomic.AtomicBoolean;

@Slf4j
@Service
@RequiredArgsConstructor
public class AdminLecturerServiceImpl implements AdminLecturerService {

    private static final String PASSWORD_CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghjkmnpqrstuvwxyz23456789";
    private static final SecureRandom RANDOM = new SecureRandom();

    private final FirebaseAuth firebaseAuth;
    private final FirebaseAuthService firebaseAuthService;
    private final UserRepository userRepository;

    @Override
    @Transactional
    public CreateLecturerResponse createLecturer(CreateLecturerRequest request) {
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new AppException(ErrorCode.LECTURER_EMAIL_EXISTS);
        }

        String tempPassword = generateTempPassword();
        UserRecord record;
        try {
            UserRecord.CreateRequest fbReq = new UserRecord.CreateRequest()
                    .setEmail(request.getEmail())
                    .setPassword(tempPassword)
                    .setDisplayName(request.getFullName());
            record = firebaseAuth.createUser(fbReq);
        } catch (FirebaseAuthException e) {
            if ("EMAIL_ALREADY_EXISTS".equals(e.getAuthErrorCode() != null ? e.getAuthErrorCode().name() : "")) {
                throw new AppException(ErrorCode.LECTURER_EMAIL_EXISTS);
            }
            log.error("Failed to create Firebase lecturer account for {}", request.getEmail(), e);
            throw new AppException(ErrorCode.FIREBASE_OPERATION_FAILED);
        }
        AtomicBoolean firebaseUserDeleted = new AtomicBoolean(false);
        registerFirebaseRollbackCleanup(record.getUid(), firebaseUserDeleted);

        try {
            firebaseAuth.setCustomUserClaims(record.getUid(), Map.of("role", Role.LECTURER.claimValue()));
        } catch (FirebaseAuthException e) {
            try {
                firebaseAuth.deleteUser(record.getUid());
                firebaseUserDeleted.set(true);
            } catch (FirebaseAuthException cleanupError) {
                log.error("Failed to delete Firebase lecturer {} after custom-claim failure", record.getUid(), cleanupError);
            }
            log.error("Failed to set lecturer custom claims for {}", record.getUid(), e);
            throw new AppException(ErrorCode.FIREBASE_OPERATION_FAILED);
        }

        try {
            UserEntity entity = UserEntity.builder()
                    .id(record.getUid())
                    .email(request.getEmail())
                    .displayName(request.getFullName())
                    .role(Role.LECTURER)
                    .faculty(request.getFaculty())
                    .phone(request.getPhone())
                    .isActive(true)
                    .mustChangePassword(true)
                    .build();
            userRepository.save(entity);
        } catch (Exception e) {
            try {
                firebaseAuth.deleteUser(record.getUid());
                firebaseUserDeleted.set(true);
            } catch (FirebaseAuthException cleanupError) {
                log.error("Failed to delete Firebase lecturer {} after database failure", record.getUid(), cleanupError);
            }
            log.error("Failed to save lecturer {} in PostgreSQL", record.getUid(), e);
            throw new AppException(ErrorCode.INTERNAL_SERVER_ERROR);
        }

        log.info("Admin created lecturer {} ({})", record.getUid(), request.getEmail());
        return CreateLecturerResponse.builder()
                .uid(record.getUid())
                .email(request.getEmail())
                .tempPassword(tempPassword)
                .build();
    }

    private String generateTempPassword() {
        StringBuilder sb = new StringBuilder(12);
        for (int i = 0; i < 12; i++) {
            sb.append(PASSWORD_CHARS.charAt(RANDOM.nextInt(PASSWORD_CHARS.length())));
        }
        return sb.toString();
    }

    private void registerFirebaseRollbackCleanup(String uid, AtomicBoolean deleted) {
        if (!TransactionSynchronizationManager.isSynchronizationActive()) {
            return;
        }
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCompletion(int status) {
                if (status != STATUS_ROLLED_BACK) {
                    return;
                }
                if (deleted.get()) {
                    return;
                }
                try {
                    firebaseAuth.deleteUser(uid);
                    deleted.set(true);
                    log.info("Deleted Firebase lecturer {} after transaction rollback", uid);
                } catch (FirebaseAuthException e) {
                    log.error("Failed to delete Firebase lecturer {} after transaction rollback", uid, e);
                }
            }
        });
    }
}
