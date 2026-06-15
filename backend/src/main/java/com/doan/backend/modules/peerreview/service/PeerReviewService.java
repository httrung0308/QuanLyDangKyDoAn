package com.doan.backend.modules.peerreview.service;

import com.doan.backend.modules.peerreview.dto.request.BatchPeerReviewRequest;
import com.doan.backend.modules.peerreview.dto.request.CreatePeerReviewRequest;
import com.doan.backend.modules.peerreview.dto.response.PeerReviewResponse;
import com.doan.backend.security.FirebaseUserPrincipal;

import java.util.List;
import java.util.UUID;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

public interface PeerReviewService {

    PeerReviewResponse submit(CreatePeerReviewRequest request, FirebaseUserPrincipal principal);

    List<PeerReviewResponse> submitBatch(BatchPeerReviewRequest request, FirebaseUserPrincipal principal);

    List<PeerReviewResponse> listByGroup(UUID groupId, FirebaseUserPrincipal principal);

    List<PeerReviewResponse> listSubmitted(UUID groupId, FirebaseUserPrincipal principal);

    Page<PeerReviewResponse> listReceived(FirebaseUserPrincipal principal, Pageable pageable);

    boolean hasSubmitted(UUID groupId, FirebaseUserPrincipal principal);
}
