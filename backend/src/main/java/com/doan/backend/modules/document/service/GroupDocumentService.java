package com.doan.backend.modules.document.service;

import com.doan.backend.modules.document.dto.request.CreateGroupDocumentRequest;
import com.doan.backend.modules.document.dto.response.GroupDocumentResponse;
import com.doan.backend.security.FirebaseUserPrincipal;

import java.util.List;
import java.util.UUID;

public interface GroupDocumentService {

    List<GroupDocumentResponse> list(UUID groupId, FirebaseUserPrincipal principal);

    GroupDocumentResponse create(UUID groupId, CreateGroupDocumentRequest request, FirebaseUserPrincipal principal);

    void delete(UUID documentId, FirebaseUserPrincipal principal);
}
