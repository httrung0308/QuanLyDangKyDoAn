package com.doan.backend.modules.registration.service;

import com.doan.backend.modules.registration.dto.request.CreateRegistrationRequest;
import com.doan.backend.modules.registration.dto.request.RejectRegistrationRequest;
import com.doan.backend.modules.registration.dto.response.RegistrationResponse;
import com.doan.backend.security.FirebaseUserPrincipal;

import java.util.List;
import java.util.UUID;

public interface RegistrationService {

    RegistrationResponse submit(CreateRegistrationRequest request, FirebaseUserPrincipal principal);

    List<RegistrationResponse> getPendingByCourse(UUID courseId, FirebaseUserPrincipal principal);

    List<RegistrationResponse> getByGroup(UUID groupId, FirebaseUserPrincipal principal);

    RegistrationResponse approve(UUID id, FirebaseUserPrincipal principal);

    RegistrationResponse reject(UUID id, RejectRegistrationRequest request, FirebaseUserPrincipal principal);

    RegistrationResponse cancel(UUID id, FirebaseUserPrincipal principal);

    RegistrationResponse approveProposedTopic(UUID topicId, UUID groupId, String reviewedBy);

    boolean hasActiveRegistration(UUID groupId);

    boolean existsActiveByTopic(UUID topicId);
}
