package com.doan.backend.modules.user.dto.request;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Partial update for the current user's profile. Fields omitted stay unchanged.
 * MSSV and role are intentionally absent — those are immutable via this endpoint.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonIgnoreProperties(ignoreUnknown = true)
public class UpdateUserRequest {

    @Size(max = 100)
    private String displayName;

    @Pattern(regexp = "^$|^[0-9]{10,11}$", message = "Phone must be 10-11 digits")
    private String phone;

    @Size(max = 512)
    private String avatarUrl;

    @Size(max = 100)
    private String faculty;

    @Size(max = 50)
    private String className;

    @Size(max = 20)
    private String academicYear;
}
