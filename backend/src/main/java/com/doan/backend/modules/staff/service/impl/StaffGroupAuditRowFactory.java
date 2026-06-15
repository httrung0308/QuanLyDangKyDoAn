package com.doan.backend.modules.staff.service.impl;

import com.doan.backend.modules.group.entity.GroupEntity;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.modules.registration.entity.RegistrationEntity;
import com.doan.backend.modules.registration.entity.RegistrationStatus;
import com.doan.backend.modules.staff.dto.response.GroupAuditRowResponse;
import com.doan.backend.modules.topic.entity.TopicEntity;
import com.doan.backend.modules.topic.repository.TopicRepository;
import com.doan.backend.modules.user.entity.UserEntity;
import com.doan.backend.modules.user.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Map;
import java.util.Collections;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

@Component
@RequiredArgsConstructor
class StaffGroupAuditRowFactory {

    private final GroupRepository groupRepository;
    private final TopicRepository topicRepository;
    private final UserRepository userRepository;

    List<GroupAuditRowResponse> rows(List<GroupEntity> groups, List<RegistrationEntity> registrations) {
        Map<UUID, Integer> memberCounts = memberCounts(groups);
        Map<String, UserEntity> users = userRepository.findAllById(groups.stream().map(GroupEntity::getLeaderId).toList())
                .stream().collect(Collectors.toMap(UserEntity::getId, Function.identity()));
        Map<UUID, RegistrationEntity> activeByGroup = activeRegistrations(registrations);
        Map<UUID, TopicEntity> topics = topicRepository.findAllById(activeByGroup.values().stream()
                        .map(RegistrationEntity::getTopicId).toList())
                .stream().collect(Collectors.toMap(TopicEntity::getId, Function.identity()));

        return groups.stream().map(g -> toRow(g, memberCounts, users, activeByGroup, topics)).toList();
    }

    private GroupAuditRowResponse toRow(
            GroupEntity group,
            Map<UUID, Integer> memberCounts,
            Map<String, UserEntity> users,
            Map<UUID, RegistrationEntity> activeByGroup,
            Map<UUID, TopicEntity> topics) {
        RegistrationEntity registration = activeByGroup.get(group.getId());
        TopicEntity topic = registration == null ? null : topics.get(registration.getTopicId());
        UserEntity leader = users.get(group.getLeaderId());
        return new GroupAuditRowResponse(
                group.getId(),
                group.getName(),
                group.getLeaderId(),
                leader == null ? null : leader.getDisplayName(),
                group.getStatus(),
                memberCounts.getOrDefault(group.getId(), 0),
                registration == null ? null : registration.getStatus(),
                topic == null ? null : topic.getId(),
                topic == null ? null : topic.getTitle(),
                group.getCreatedAt());
    }

    private Map<UUID, Integer> memberCounts(List<GroupEntity> groups) {
        if (groups.isEmpty()) {
            return Collections.emptyMap();
        }
        return groupRepository.countMembersBatch(groups.stream().map(GroupEntity::getId).toList())
                .stream().collect(Collectors.toMap(row -> (UUID) row[0], row -> ((Number) row[1]).intValue()));
    }

    private Map<UUID, RegistrationEntity> activeRegistrations(List<RegistrationEntity> registrations) {
        return registrations.stream()
                .filter(r -> RegistrationStatus.PENDING.equals(r.getStatus())
                        || RegistrationStatus.APPROVED.equals(r.getStatus()))
                .collect(Collectors.toMap(RegistrationEntity::getGroupId, Function.identity(), (a, b) -> a));
    }
}
