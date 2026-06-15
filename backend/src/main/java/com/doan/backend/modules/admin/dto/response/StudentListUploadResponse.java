package com.doan.backend.modules.admin.dto.response;

import lombok.Builder;
import lombok.Data;

import java.util.List;

@Data
@Builder
public class StudentListUploadResponse {

    private int successCount;
    private int failedCount;
    private List<String> failedRows;
}
