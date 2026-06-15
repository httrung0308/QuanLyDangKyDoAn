package com.doan.backend.modules.document.service.impl;

import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.document.dto.request.CreateGroupDocumentRequest;
import com.doan.backend.modules.document.dto.response.GroupDocumentResponse;
import com.doan.backend.modules.document.entity.GroupDocumentEntity;
import com.doan.backend.modules.document.repository.GroupDocumentRepository;
import com.doan.backend.modules.document.service.GroupDocumentService;
import com.doan.backend.modules.group.entity.GroupEntity;
import com.doan.backend.modules.group.repository.GroupMemberRepository;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.security.FirebaseUserPrincipal;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;
import java.net.URI;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;

@Service
@RequiredArgsConstructor
public class GroupDocumentServiceImpl implements GroupDocumentService {

    private static final Set<String> ALLOWED_TYPES = Set.of(
            "pdf", "docx", "pptx", "xls", "xlsx", "txt", "jpg", "jpeg", "png", "zip");
    private static final long MAX_FILE_SIZE_BYTES = 10L * 1024L * 1024L;

    private final GroupDocumentRepository documentRepository;
    private final GroupRepository groupRepository;
    private final GroupMemberRepository groupMemberRepository;

    @Override
    @Transactional(readOnly = true)
    public List<GroupDocumentResponse> list(UUID groupId, FirebaseUserPrincipal principal) {
        requireMember(groupId, principal.getUid());
        return documentRepository.findByGroupIdOrderByCreatedAtDesc(groupId).stream()
                .map(this::toResponse)
                .toList();
    }

    @Override
    @Transactional
    public GroupDocumentResponse create(UUID groupId, CreateGroupDocumentRequest request, FirebaseUserPrincipal principal) {
        requireMember(groupId, principal.getUid());
        String fileType = normalizeType(request.getFileType());
        validateMetadata(groupId, request);
        GroupDocumentEntity entity = GroupDocumentEntity.builder()
                .id(UUID.randomUUID())
                .groupId(groupId)
                .name(request.getName().trim())
                .downloadUrl(request.getDownloadUrl().trim())
                .storagePath(request.getStoragePath().trim())
                .fileType(fileType)
                .sizeBytes(request.getSizeBytes())
                .uploadedBy(principal.getUid())
                .uploadedByName(request.getUploadedByName())
                .build();
        return toResponse(documentRepository.save(entity));
    }

    @Override
    @Transactional
    public void delete(UUID documentId, FirebaseUserPrincipal principal) {
        GroupDocumentEntity document = documentRepository.findById(documentId)
                .orElseThrow(() -> new AppException(ErrorCode.DOCUMENT_NOT_FOUND));
        requireMember(document.getGroupId(), principal.getUid());
        GroupEntity group = groupRepository.findById(document.getGroupId())
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));
        boolean isLeader = group.getLeaderId().equals(principal.getUid());
        boolean isUploader = document.getUploadedBy().equals(principal.getUid());
        if (!isLeader && !isUploader) {
            throw new AppException(ErrorCode.ACCESS_DENIED);
        }
        documentRepository.delete(document);
    }

    private void validateMetadata(UUID groupId, CreateGroupDocumentRequest request) {
        if (request.getSizeBytes() <= 0 || request.getSizeBytes() > MAX_FILE_SIZE_BYTES) {
            throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
        }
        String expectedPrefix = "groups/" + groupId + "/documents/";
        String storagePath = request.getStoragePath() == null ? "" : request.getStoragePath().trim();
        if (!storagePath.startsWith(expectedPrefix) || storagePath.contains("..")
                || storagePath.contains("\\") || storagePath.endsWith("/")) {
            throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
        }
        String downloadUrl = request.getDownloadUrl() == null ? "" : request.getDownloadUrl().trim();
        String urlObjectPath = resolveStorageObjectPath(downloadUrl);
        if (!storagePath.equals(urlObjectPath)) {
            throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
        }
    }

    private String resolveStorageObjectPath(String downloadUrl) {
        try {
            URI uri = URI.create(downloadUrl);
            if (!"https".equalsIgnoreCase(uri.getScheme())) {
                throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
            }
            String host = uri.getHost();
            String rawPath = uri.getRawPath();
            if ("firebasestorage.googleapis.com".equalsIgnoreCase(host)) {
                int marker = rawPath.indexOf("/o/");
                if (marker < 0) {
                    throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
                }
                return URLDecoder.decode(rawPath.substring(marker + 3), StandardCharsets.UTF_8);
            }
            if ("storage.googleapis.com".equalsIgnoreCase(host)) {
                String path = URLDecoder.decode(rawPath, StandardCharsets.UTF_8);
                String[] parts = path.split("/", 3);
                if (parts.length < 3) {
                    throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
                }
                return parts[2];
            }
            throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
        } catch (IllegalArgumentException e) {
            throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
        }
    }

    private void requireMember(UUID groupId, String userId) {
        if (!groupMemberRepository.existsByGroupIdAndUserId(groupId, userId)) {
            throw new AppException(ErrorCode.NOT_GROUP_MEMBER);
        }
    }

    private String normalizeType(String raw) {
        String value = raw == null ? "" : raw.trim().toLowerCase(Locale.ROOT);
        if (!ALLOWED_TYPES.contains(value)) {
            throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
        }
        return value;
    }

    private GroupDocumentResponse toResponse(GroupDocumentEntity entity) {
        return GroupDocumentResponse.builder()
                .id(entity.getId())
                .groupId(entity.getGroupId())
                .name(entity.getName())
                .downloadUrl(entity.getDownloadUrl())
                .storagePath(entity.getStoragePath())
                .fileType(entity.getFileType())
                .sizeBytes(entity.getSizeBytes())
                .uploadedBy(entity.getUploadedBy())
                .uploadedByName(entity.getUploadedByName())
                .createdAt(entity.getCreatedAt())
                .build();
    }
}
