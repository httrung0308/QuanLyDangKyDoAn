package com.doan.backend.modules.admin.dto.response;

import com.doan.backend.modules.admin.dto.request.StudentRosterRowRequest;
import lombok.Builder;
import lombok.Data;

import java.util.List;

@Data
@Builder
public class StudentRosterPreviewResponse {
    private List<StudentRosterRowRequest> rows;
    private List<String> failedRows;
}
