package com.doan.backend.modules.admin.service.impl;

import com.doan.backend.modules.admin.entity.FirebaseStatusSyncEntity;
import com.doan.backend.modules.admin.repository.FirebaseStatusSyncRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class FirebaseStatusSyncQueueService {
    private final FirebaseStatusSyncRepository syncRepository;

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void enqueue(String uid, boolean desiredDisabled, String reason) {
        syncRepository.save(FirebaseStatusSyncEntity.pending(uid, desiredDisabled, reason));
    }
}
