package com.doan.backend.modules.document.controller;

import com.doan.backend.common.dto.ApiResponse;
import com.doan.backend.modules.document.dto.request.CreateGroupDocumentRequest;
import com.doan.backend.modules.document.dto.response.GroupDocumentResponse;
import com.doan.backend.modules.document.service.GroupDocumentService;
import com.doan.backend.security.FirebaseUserPrincipal;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
public class GroupDocumentController {

    private final GroupDocumentService documentService;

    @GetMapping("/groups/{id}/documents")
    public ApiResponse<List<GroupDocumentResponse>> list(
            @PathVariable("id") UUID groupId,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(documentService.list(groupId, principal));
    }

    @PostMapping("/groups/{id}/documents/metadata")
    public ApiResponse<GroupDocumentResponse> create(
            @PathVariable("id") UUID groupId,
            @Valid @RequestBody CreateGroupDocumentRequest request,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        return ApiResponse.success(documentService.create(groupId, request, principal), "Document metadata created");
    }

    @DeleteMapping("/group-documents/{id}")
    public ApiResponse<Void> delete(
            @PathVariable UUID id,
            @AuthenticationPrincipal FirebaseUserPrincipal principal) {
        documentService.delete(id, principal);
        return ApiResponse.success(null, "Document metadata deleted");
    }
}
