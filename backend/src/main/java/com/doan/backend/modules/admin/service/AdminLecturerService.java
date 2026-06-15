package com.doan.backend.modules.admin.service;

import com.doan.backend.modules.admin.dto.request.CreateLecturerRequest;
import com.doan.backend.modules.admin.dto.response.CreateLecturerResponse;

public interface AdminLecturerService {

    CreateLecturerResponse createLecturer(CreateLecturerRequest request);
}
