package com.doan.backend.modules.document;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.document.dto.request.CreateGroupDocumentRequest;
import com.doan.backend.modules.document.dto.response.GroupDocumentResponse;
import com.doan.backend.modules.document.entity.GroupDocumentEntity;
import com.doan.backend.modules.document.repository.GroupDocumentRepository;
import com.doan.backend.modules.document.service.impl.GroupDocumentServiceImpl;
import com.doan.backend.modules.group.entity.GroupEntity;
import com.doan.backend.modules.group.repository.GroupMemberRepository;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.security.FirebaseUserPrincipal;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class GroupDocumentServiceTest {

    @Mock
    private GroupDocumentRepository documentRepository;
    @Mock
    private GroupRepository groupRepository;
    @Mock
    private GroupMemberRepository groupMemberRepository;

    @InjectMocks
    private GroupDocumentServiceImpl documentService;

    private UUID groupId;
    private UUID documentId;
    private FirebaseUserPrincipal member;

    @BeforeEach
    void setUp() {
        groupId = UUID.randomUUID();
        documentId = UUID.randomUUID();
        member = new FirebaseUserPrincipal("member-1", "member@test.com", Role.STUDENT);
    }

    @Test
    void list_asMember_returnsMetadata() {
        when(groupMemberRepository.existsByGroupIdAndUserId(groupId, member.getUid())).thenReturn(true);
        when(documentRepository.findByGroupIdOrderByCreatedAtDesc(groupId)).thenReturn(List.of(document()));

        List<GroupDocumentResponse> result = documentService.list(groupId, member);

        assertThat(result).hasSize(1);
        assertThat(result.get(0).getName()).isEqualTo("spec.pdf");
    }

    @Test
    void create_asMember_persistsMetadata() {
        when(groupMemberRepository.existsByGroupIdAndUserId(groupId, member.getUid())).thenReturn(true);
        when(documentRepository.save(any(GroupDocumentEntity.class))).thenAnswer(inv -> inv.getArgument(0));

        GroupDocumentResponse response = documentService.create(groupId, request(), member);

        assertThat(response.getUploadedBy()).isEqualTo(member.getUid());
        assertThat(response.getFileType()).isEqualTo("pdf");
    }

    @Test
    void create_withWrongStoragePath_throws() {
        when(groupMemberRepository.existsByGroupIdAndUserId(groupId, member.getUid())).thenReturn(true);
        CreateGroupDocumentRequest request = request();
        request.setStoragePath("groups/%s/documents/spec.pdf".formatted(UUID.randomUUID()));

        assertThatThrownBy(() -> documentService.create(groupId, request, member))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode()).isEqualTo(ErrorCode.DOCUMENT_FILE_INVALID));
    }

    @Test
    void create_withUrlForDifferentObject_throws() {
        when(groupMemberRepository.existsByGroupIdAndUserId(groupId, member.getUid())).thenReturn(true);
        CreateGroupDocumentRequest request = request();
        request.setDownloadUrl("https://firebasestorage.googleapis.com/v0/b/demo/o/groups%2Fother%2Fdocuments%2Fspec.pdf");

        assertThatThrownBy(() -> documentService.create(groupId, request, member))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode()).isEqualTo(ErrorCode.DOCUMENT_FILE_INVALID));
    }

    @Test
    void create_withExpectedPathOnlyInQuery_throws() {
        when(groupMemberRepository.existsByGroupIdAndUserId(groupId, member.getUid())).thenReturn(true);
        CreateGroupDocumentRequest request = request();
        request.setDownloadUrl(
                "https://firebasestorage.googleapis.com/v0/b/demo/o/groups%%2Fother%%2Fdocuments%%2Fspec.pdf?alt=media&hint=groups%%2F%s%%2Fdocuments%%2Fspec.pdf"
                        .formatted(groupId));

        assertThatThrownBy(() -> documentService.create(groupId, request, member))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode()).isEqualTo(ErrorCode.DOCUMENT_FILE_INVALID));
    }

    @Test
    void create_withOversizedFile_throws() {
        when(groupMemberRepository.existsByGroupIdAndUserId(groupId, member.getUid())).thenReturn(true);
        CreateGroupDocumentRequest request = request();
        request.setSizeBytes(10 * 1024 * 1024 + 1);

        assertThatThrownBy(() -> documentService.create(groupId, request, member))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode()).isEqualTo(ErrorCode.DOCUMENT_FILE_INVALID));
    }

    @Test
    void create_asNonMember_throws() {
        when(groupMemberRepository.existsByGroupIdAndUserId(groupId, member.getUid())).thenReturn(false);

        assertThatThrownBy(() -> documentService.create(groupId, request(), member))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode()).isEqualTo(ErrorCode.NOT_GROUP_MEMBER));
    }

    @Test
    void delete_asUploader_deletesMetadata() {
        GroupDocumentEntity document = document();
        when(groupMemberRepository.existsByGroupIdAndUserId(groupId, member.getUid())).thenReturn(true);
        when(documentRepository.findById(documentId)).thenReturn(Optional.of(document));
        when(groupRepository.findById(groupId)).thenReturn(Optional.of(GroupEntity.builder()
                .id(groupId)
                .leaderId("leader-1")
                .build()));

        documentService.delete(documentId, member);

        verify(documentRepository).delete(document);
    }

    @Test
    void delete_asRemovedUploader_throws() {
        GroupDocumentEntity document = document();
        when(documentRepository.findById(documentId)).thenReturn(Optional.of(document));
        when(groupMemberRepository.existsByGroupIdAndUserId(groupId, member.getUid())).thenReturn(false);

        assertThatThrownBy(() -> documentService.delete(documentId, member))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode()).isEqualTo(ErrorCode.NOT_GROUP_MEMBER));
    }

    private CreateGroupDocumentRequest request() {
        CreateGroupDocumentRequest request = new CreateGroupDocumentRequest();
        request.setName("spec.pdf");
        request.setDownloadUrl(
                "https://firebasestorage.googleapis.com/v0/b/demo/o/groups%%2F%s%%2Fdocuments%%2Fspec.pdf".formatted(groupId));
        request.setStoragePath("groups/%s/documents/spec.pdf".formatted(groupId));
        request.setFileType("PDF");
        request.setSizeBytes(1024);
        request.setUploadedByName("Member One");
        return request;
    }

    private GroupDocumentEntity document() {
        return GroupDocumentEntity.builder()
                .id(documentId)
                .groupId(groupId)
                .name("spec.pdf")
                .downloadUrl("https://firebasestorage.googleapis.com/v0/b/demo/o/groups%%2F%s%%2Fdocuments%%2Fspec.pdf".formatted(groupId))
                .storagePath("groups/%s/documents/spec.pdf".formatted(groupId))
                .fileType("pdf")
                .sizeBytes(1024)
                .uploadedBy(member.getUid())
                .uploadedByName("Member One")
                .build();
    }
}
