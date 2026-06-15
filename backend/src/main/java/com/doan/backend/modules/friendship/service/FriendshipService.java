package com.doan.backend.modules.friendship.service;

import com.doan.backend.modules.friendship.dto.request.SendFriendRequest;
import com.doan.backend.modules.friendship.dto.response.FriendshipResponse;
import com.doan.backend.security.FirebaseUserPrincipal;

import java.util.List;
import java.util.UUID;

public interface FriendshipService {

    FriendshipResponse sendRequest(SendFriendRequest request, FirebaseUserPrincipal principal);

    List<FriendshipResponse> list(String status, FirebaseUserPrincipal principal);

    List<FriendshipResponse> listPendingReceived(FirebaseUserPrincipal principal);

    List<FriendshipResponse> listPendingSent(FirebaseUserPrincipal principal);

    FriendshipResponse accept(UUID id, FirebaseUserPrincipal principal);

    FriendshipResponse reject(UUID id, FirebaseUserPrincipal principal);

    void unfriend(UUID id, FirebaseUserPrincipal principal);
}
