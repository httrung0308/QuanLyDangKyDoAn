package com.doan.backend.modules.user.dto.response;

import com.doan.backend.common.enums.Role;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.Instant;
import java.time.LocalDate;

/** Full user profile; returned from /users/me and admin detail endpoints. */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserResponse {

    private String id;
    private String email;
    private String displayName;
    private Role role;
    private String mssv;
    private LocalDate dob;
    private String faculty;
    private String className;
    private String academicYear;
    private String phone;
    private String avatarUrl;
    private Boolean isActive;
    private Boolean mustChangePassword;
    private Instant createdAt;
    private Instant updatedAt;
}
