package com.doan.backend.modules.admin.dto.request;

import lombok.Data;

@Data
public class StudentRosterRowRequest {
    private String mssv;
    private String fullName;
    private String className;
}
