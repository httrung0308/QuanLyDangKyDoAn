package com.doan.backend.modules.user.dto.request;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Past;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

/**
 * Student self-registration payload. Has NO {@code role} field by design —
 * role is hard-coded to STUDENT server-side to prevent self-escalation. Any
 * extra fields a client sends (including "role") are silently ignored.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonIgnoreProperties(ignoreUnknown = true)
public class RegisterUserRequest {

    @NotBlank(message = "MSSV is required")
    @Pattern(regexp = "\\d{10}", message = "MSSV must be exactly 10 digits")
    private String mssv;

    @NotBlank(message = "Display name is required")
    @Size(max = 100)
    private String displayName;

    @NotNull(message = "Date of birth is required")
    @Past(message = "Date of birth must be in the past")
    private LocalDate dob;

    @NotBlank(message = "Faculty is required")
    @Size(max = 100)
    private String faculty;

    @NotBlank(message = "Class name is required")
    @Size(max = 50)
    private String className;

    @NotBlank(message = "Academic year is required")
    @Size(max = 20)
    private String academicYear;

    @Pattern(regexp = "^$|^[0-9]{10,11}$", message = "Phone must be 10-11 digits")
    private String phone;

    @Size(max = 512)
    private String avatarUrl;

    @NotBlank(message = "Firebase ID token is required")
    private String idToken;
}
