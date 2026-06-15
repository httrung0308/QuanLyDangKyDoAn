package com.doan.backend.modules.admin.dto.request;

import lombok.Data;

import java.util.ArrayList;
import java.util.List;

@Data
public class StudentRosterImportRequest {
    private List<StudentRosterRowRequest> rows = new ArrayList<>();
}
