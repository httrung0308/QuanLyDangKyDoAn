package com.doan.backend.modules.joinrequest.service;

import com.doan.backend.modules.joinrequest.dto.response.JoinRequestResponse;
import com.doan.backend.security.FirebaseUserPrincipal;

import java.util.List;
import java.util.UUID;

public interface JoinRequestService {

    JoinRequestResponse request(UUID groupId, FirebaseUserPrincipal principal);

    List<JoinRequestResponse> getPendingRequests(UUID groupId, FirebaseUserPrincipal principal);

    JoinRequestResponse approve(UUID id, FirebaseUserPrincipal principal);

    JoinRequestResponse reject(UUID id, FirebaseUserPrincipal principal);
}
