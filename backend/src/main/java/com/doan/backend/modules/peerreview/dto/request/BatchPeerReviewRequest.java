package com.doan.backend.modules.peerreview.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class BatchPeerReviewRequest {

    @Valid
    @NotEmpty
    @Size(max = 50)
    private List<CreatePeerReviewRequest> reviews;
}
