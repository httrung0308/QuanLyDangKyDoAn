package com.doan.backend.modules.peerreview.dto.request;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.UUID;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CreatePeerReviewRequest {

    @NotNull
    private UUID groupId;

    @NotBlank
    private String revieweeId;

    @NotNull
    @Min(1) @Max(5)
    private Short contribution;

    @NotNull
    @Min(1) @Max(5)
    private Short cooperation;

    @NotNull
    @Min(1) @Max(5)
    private Short punctuality;

    private String comment;

    @Builder.Default
    private Boolean anonymous = Boolean.TRUE;
}
