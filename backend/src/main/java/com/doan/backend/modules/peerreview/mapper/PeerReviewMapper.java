package com.doan.backend.modules.peerreview.mapper;

import com.doan.backend.modules.peerreview.dto.response.PeerReviewResponse;
import com.doan.backend.modules.peerreview.entity.PeerReviewEntity;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface PeerReviewMapper {

    PeerReviewResponse toResponse(PeerReviewEntity entity);
}
