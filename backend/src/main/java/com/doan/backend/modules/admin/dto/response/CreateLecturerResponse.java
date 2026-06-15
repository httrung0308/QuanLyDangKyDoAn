package com.doan.backend.modules.admin.dto.response;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class CreateLecturerResponse {

    private String uid;
    private String email;
    private String tempPassword;
}
