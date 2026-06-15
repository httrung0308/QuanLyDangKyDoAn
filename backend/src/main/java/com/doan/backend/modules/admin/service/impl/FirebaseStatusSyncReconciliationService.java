package com.doan.backend.modules.admin.service.impl;

import com.doan.backend.modules.admin.repository.FirebaseStatusSyncRepository;
import com.doan.backend.modules.user.repository.UserRepository;
import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseAuthException;
import com.google.firebase.auth.UserRecord;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Slf4j
@Service
@RequiredArgsConstructor
public class FirebaseStatusSyncReconciliationService {
    private final FirebaseStatusSyncRepository syncRepository;
    private final FirebaseAuth firebaseAuth;
    private final UserRepository userRepository;

    @Scheduled(fixedDelayString = "${admin.firebase-status-sync-delay-ms:60000}")
    @Transactional
    public void reconcilePendingStatuses() {
        for (var pending : syncRepository.findTop100ByOrderByCreatedAtAsc()) {
            var user = userRepository.findByIdForUpdate(pending.getUid());
            if (user.isEmpty()) {
                syncRepository.delete(pending);
                continue;
            }
            try {
                firebaseAuth.updateUser(new UserRecord.UpdateRequest(pending.getUid())
                        .setDisabled(!user.get().getIsActive()));
                syncRepository.delete(pending);
                log.info("Reconciled Firebase status for uid={}", pending.getUid());
            } catch (FirebaseAuthException e) {
                log.error("Firebase reconciliation still pending for uid={}: {}",
                        pending.getUid(), e.getMessage());
            }
        }
    }
}
