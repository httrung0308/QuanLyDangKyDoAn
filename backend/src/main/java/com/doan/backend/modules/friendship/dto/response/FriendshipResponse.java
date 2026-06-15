package com.doan.backend.modules.friendship.dto.response;

import com.doan.backend.modules.user.dto.response.UserSummaryResponse;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.Instant;
import java.util.UUID;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class FriendshipResponse {

    private UUID id;
    private String senderId;
    private String receiverId;
    private String status;
    private Instant createdAt;
    private Instant acceptedAt;

    /** The "other user" from the caller's perspective — populated on list endpoints. */
    private UserSummaryResponse otherUser;
}
