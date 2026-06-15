package com.doan.backend.modules.group.service;

import com.doan.backend.modules.group.dto.request.CreateGroupRequest;
import com.doan.backend.modules.group.dto.request.JoinByCodeRequest;
import com.doan.backend.modules.group.dto.request.TransferLeaderRequest;
import com.doan.backend.modules.group.dto.request.UpdateGroupRequest;
import com.doan.backend.modules.group.dto.response.GroupResponse;
import com.doan.backend.modules.group.dto.response.GroupSummaryResponse;
import com.doan.backend.security.FirebaseUserPrincipal;

import java.util.List;
import java.util.UUID;

public interface GroupService {

    GroupResponse createGroup(CreateGroupRequest request, FirebaseUserPrincipal principal);

    GroupResponse getGroup(UUID id, FirebaseUserPrincipal principal);

    List<GroupSummaryResponse> getMyGroups(FirebaseUserPrincipal principal);

    List<GroupSummaryResponse> getGroupsByCourse(UUID courseId, FirebaseUserPrincipal principal);

    List<GroupSummaryResponse> getOpenGroupsByCourse(UUID courseId, FirebaseUserPrincipal principal);

    GroupResponse previewByInviteCode(String inviteCode, FirebaseUserPrincipal principal);

    GroupResponse updateGroup(UUID id, UpdateGroupRequest request, FirebaseUserPrincipal principal);

    GroupResponse joinByCode(JoinByCodeRequest request, FirebaseUserPrincipal principal);

    void kickMember(UUID groupId, String userId, FirebaseUserPrincipal principal);

    void leaveGroup(UUID groupId, FirebaseUserPrincipal principal);

    GroupResponse transferLeader(UUID groupId, TransferLeaderRequest request, FirebaseUserPrincipal principal);

    void deleteGroup(UUID groupId, FirebaseUserPrincipal principal);
}
