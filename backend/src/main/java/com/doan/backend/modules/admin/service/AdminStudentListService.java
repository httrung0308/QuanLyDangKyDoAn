package com.doan.backend.modules.admin.service;

import com.doan.backend.modules.admin.dto.request.StudentRosterImportRequest;
import com.doan.backend.modules.admin.dto.response.StudentListUploadResponse;
import com.doan.backend.modules.admin.dto.response.StudentRosterPreviewResponse;
import org.springframework.web.multipart.MultipartFile;

import java.util.UUID;

public interface AdminStudentListService {

    StudentListUploadResponse uploadStudentList(UUID courseId, MultipartFile file, String mode);

    StudentRosterPreviewResponse previewStudentList(MultipartFile file);

    StudentListUploadResponse importStudentRows(UUID courseId, StudentRosterImportRequest request, String mode);

    void disableUser(String uid);

    void enableUser(String uid);
}
