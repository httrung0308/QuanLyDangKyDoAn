package com.doan.backend.modules.topic.service.impl;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.topic.dto.request.CreateTopicAttachmentRequest;
import com.doan.backend.modules.topic.dto.response.TopicAttachmentResponse;
import com.doan.backend.modules.topic.entity.TopicAttachmentEntity;
import com.doan.backend.modules.topic.entity.TopicEntity;
import com.doan.backend.modules.topic.repository.TopicAttachmentRepository;
import com.doan.backend.modules.topic.repository.TopicRepository;
import com.doan.backend.modules.topic.service.TopicAttachmentService;
import com.doan.backend.security.FirebaseUserPrincipal;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.net.URI;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class TopicAttachmentServiceImpl implements TopicAttachmentService {

    private static final Set<String> ALLOWED_TYPES = Set.of("pdf", "docx", "pptx", "jpg", "jpeg", "png", "zip");
    private static final long MAX_FILE_SIZE_BYTES = 10L * 1024L * 1024L;

    private final TopicRepository topicRepository;
    private final TopicAttachmentRepository attachmentRepository;

    @Override
    @Transactional
    public TopicAttachmentResponse create(UUID topicId, CreateTopicAttachmentRequest request, FirebaseUserPrincipal principal) {
        TopicEntity topic = loadTopic(topicId);
        requireOwnerOrAdmin(topic, principal);
        String fileType = normalizeType(request.getFileType());
        validateMetadata(topicId, request);
        TopicAttachmentEntity entity = TopicAttachmentEntity.builder()
                .id(UUID.randomUUID())
                .topicId(topicId)
                .fileName(request.getFileName().trim())
                .url(request.getDownloadUrl().trim())
                .storagePath(request.getStoragePath().trim())
                .fileType(fileType)
                .sizeBytes(request.getSizeBytes())
                .uploadedBy(principal.getUid())
                .build();
        return toResponse(attachmentRepository.save(entity));
    }

    @Override
    @Transactional
    public void delete(UUID attachmentId, FirebaseUserPrincipal principal) {
        TopicAttachmentEntity attachment = attachmentRepository.findById(attachmentId)
                .orElseThrow(() -> new AppException(ErrorCode.TOPIC_ATTACHMENT_NOT_FOUND));
        TopicEntity topic = loadTopic(attachment.getTopicId());
        requireOwnerOrAdmin(topic, principal);
        attachmentRepository.delete(attachment);
    }

    private TopicEntity loadTopic(UUID topicId) {
        return topicRepository.findById(topicId)
                .orElseThrow(() -> new AppException(ErrorCode.TOPIC_NOT_FOUND));
    }

    private void requireOwnerOrAdmin(TopicEntity topic, FirebaseUserPrincipal principal) {
        if (principal.getRole() == Role.ADMIN) return;
        if (principal.getRole() == Role.LECTURER && principal.getUid().equals(topic.getLecturerId())) return;
        throw new AppException(ErrorCode.TOPIC_NOT_LECTURER_OWNER);
    }

    private String normalizeType(String raw) {
        String value = raw == null ? "" : raw.trim().toLowerCase(Locale.ROOT);
        if (!ALLOWED_TYPES.contains(value)) {
            throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
        }
        return value;
    }

    private void validateMetadata(UUID topicId, CreateTopicAttachmentRequest request) {
        if (request.getSizeBytes() <= 0 || request.getSizeBytes() > MAX_FILE_SIZE_BYTES) {
            throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
        }
        String storagePath = request.getStoragePath() == null ? "" : request.getStoragePath().trim();
        String expectedPrefix = "topics/" + topicId + "/attachments/";
        if (!storagePath.startsWith(expectedPrefix) || storagePath.contains("..")
                || storagePath.contains("\\") || storagePath.endsWith("/")) {
            throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
        }
        if (!storagePath.equals(resolveStorageObjectPath(request.getDownloadUrl()))) {
            throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
        }
    }

    private String resolveStorageObjectPath(String downloadUrl) {
        try {
            URI uri = URI.create(downloadUrl == null ? "" : downloadUrl.trim());
            if (!"https".equalsIgnoreCase(uri.getScheme())) {
                throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
            }
            String host = uri.getHost();
            String rawPath = uri.getRawPath();
            if ("firebasestorage.googleapis.com".equalsIgnoreCase(host)) {
                int marker = rawPath.indexOf("/o/");
                if (marker < 0) throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
                return URLDecoder.decode(rawPath.substring(marker + 3), StandardCharsets.UTF_8);
            }
            if ("storage.googleapis.com".equalsIgnoreCase(host)) {
                String path = URLDecoder.decode(rawPath, StandardCharsets.UTF_8);
                String[] parts = path.split("/", 3);
                if (parts.length < 3) throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
                return parts[2];
            }
            throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
        } catch (IllegalArgumentException e) {
            throw new AppException(ErrorCode.DOCUMENT_FILE_INVALID);
        }
    }

    private TopicAttachmentResponse toResponse(TopicAttachmentEntity entity) {
        return TopicAttachmentResponse.builder()
                .id(entity.getId())
                .topicId(entity.getTopicId())
                .fileName(entity.getFileName())
                .downloadUrl(entity.getUrl())
                .storagePath(entity.getStoragePath())
                .fileType(entity.getFileType())
                .sizeBytes(entity.getSizeBytes())
                .uploadedBy(entity.getUploadedBy())
                .uploadedAt(entity.getUploadedAt())
                .build();
    }
}
