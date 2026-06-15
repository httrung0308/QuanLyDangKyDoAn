package com.doan.backend.modules.topic;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.topic.dto.request.CreateTopicAttachmentRequest;
import com.doan.backend.modules.topic.dto.response.TopicAttachmentResponse;
import com.doan.backend.modules.topic.entity.TopicAttachmentEntity;
import com.doan.backend.modules.topic.entity.TopicEntity;
import com.doan.backend.modules.topic.repository.TopicAttachmentRepository;
import com.doan.backend.modules.topic.repository.TopicRepository;
import com.doan.backend.modules.topic.service.impl.TopicAttachmentServiceImpl;
import com.doan.backend.security.FirebaseUserPrincipal;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class TopicAttachmentServiceTest {

    @Mock
    private TopicRepository topicRepository;
    @Mock
    private TopicAttachmentRepository attachmentRepository;

    @InjectMocks
    private TopicAttachmentServiceImpl service;

    private UUID topicId;
    private UUID attachmentId;
    private FirebaseUserPrincipal lecturer;
    private TopicEntity topic;

    @BeforeEach
    void setUp() {
        topicId = UUID.randomUUID();
        attachmentId = UUID.randomUUID();
        lecturer = new FirebaseUserPrincipal("lecturer-1", "lecturer@test.com", Role.LECTURER);
        topic = TopicEntity.builder().id(topicId).lecturerId(lecturer.getUid()).build();
    }

    @Test
    void create_asOwner_persistsMetadata() {
        when(topicRepository.findById(topicId)).thenReturn(Optional.of(topic));
        when(attachmentRepository.save(any(TopicAttachmentEntity.class))).thenAnswer(inv -> inv.getArgument(0));

        TopicAttachmentResponse response = service.create(topicId, request(), lecturer);

        assertThat(response.getFileName()).isEqualTo("brief.pdf");
        assertThat(response.getStoragePath()).startsWith("topics/" + topicId);
    }

    @Test
    void create_asStudent_throws() {
        when(topicRepository.findById(topicId)).thenReturn(Optional.of(topic));
        FirebaseUserPrincipal student = new FirebaseUserPrincipal("student-1", "student@test.com", Role.STUDENT);

        assertThatThrownBy(() -> service.create(topicId, request(), student))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.TOPIC_NOT_LECTURER_OWNER));
    }

    @Test
    void create_withMismatchedUrl_throws() {
        when(topicRepository.findById(topicId)).thenReturn(Optional.of(topic));
        CreateTopicAttachmentRequest request = request();
        request.setDownloadUrl("https://firebasestorage.googleapis.com/v0/b/demo/o/topics%2Fother%2Fattachments%2Fbrief.pdf");

        assertThatThrownBy(() -> service.create(topicId, request, lecturer))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.DOCUMENT_FILE_INVALID));
    }

    @Test
    void delete_asOwner_deletesMetadata() {
        TopicAttachmentEntity attachment = attachment();
        when(attachmentRepository.findById(attachmentId)).thenReturn(Optional.of(attachment));
        when(topicRepository.findById(topicId)).thenReturn(Optional.of(topic));

        service.delete(attachmentId, lecturer);

        verify(attachmentRepository).delete(attachment);
    }

    private CreateTopicAttachmentRequest request() {
        CreateTopicAttachmentRequest request = new CreateTopicAttachmentRequest();
        request.setFileName("brief.pdf");
        request.setStoragePath("topics/%s/attachments/brief.pdf".formatted(topicId));
        request.setDownloadUrl(
                "https://firebasestorage.googleapis.com/v0/b/demo/o/topics%%2F%s%%2Fattachments%%2Fbrief.pdf".formatted(topicId));
        request.setFileType("pdf");
        request.setSizeBytes(1024);
        return request;
    }

    private TopicAttachmentEntity attachment() {
        return TopicAttachmentEntity.builder()
                .id(attachmentId)
                .topicId(topicId)
                .fileName("brief.pdf")
                .url("https://firebasestorage.googleapis.com/v0/b/demo/o/topics%2Fdemo%2Fattachments%2Fbrief.pdf")
                .storagePath("topics/%s/attachments/brief.pdf".formatted(topicId))
                .fileType("pdf")
                .sizeBytes(1024L)
                .uploadedBy(lecturer.getUid())
                .build();
    }
}
