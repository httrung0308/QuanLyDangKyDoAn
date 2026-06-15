package com.doan.backend.modules.user.dto.response;

import com.doan.backend.common.enums.Role;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/** Lightweight user projection used in list/search endpoints. */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserSummaryResponse {

    private String id;
    private String email;
    private String displayName;
    private Role role;
    private String mssv;
    private String faculty;
    private String avatarUrl;
    private Boolean isActive;
}
