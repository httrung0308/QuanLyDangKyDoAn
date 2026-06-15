package com.doan.backend.modules.topic.service.impl;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.course.dto.response.CourseResponse;
import com.doan.backend.modules.course.service.CourseService;
import com.doan.backend.modules.group.entity.GroupEntity;
import com.doan.backend.modules.group.entity.GroupMemberEntity;
import com.doan.backend.modules.group.entity.GroupStatus;
import com.doan.backend.modules.group.repository.GroupMemberRepository;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.modules.registration.entity.RegistrationEntity;
import com.doan.backend.modules.registration.entity.RegistrationStatus;
import com.doan.backend.modules.registration.repository.RegistrationRepository;
import com.doan.backend.modules.topic.dto.request.CreateTopicRequest;
import com.doan.backend.modules.topic.dto.request.UpdateTopicRequest;
import com.doan.backend.modules.topic.dto.response.TopicResponse;
import com.doan.backend.modules.topic.dto.response.TopicAttachmentResponse;
import com.doan.backend.modules.topic.dto.response.TopicSummaryResponse;
import com.doan.backend.modules.topic.entity.TopicAttachmentEntity;
import com.doan.backend.modules.topic.entity.TopicDifficulty;
import com.doan.backend.modules.topic.entity.TopicEntity;
import com.doan.backend.modules.topic.entity.TopicStatus;
import com.doan.backend.modules.topic.event.TopicEventPublisher;
import com.doan.backend.modules.topic.mapper.TopicMapper;
import com.doan.backend.modules.topic.repository.TopicAttachmentRepository;
import com.doan.backend.modules.topic.repository.TopicRepository;
import com.doan.backend.modules.topic.service.TopicService;
import com.doan.backend.modules.registration.service.RegistrationService;
import com.doan.backend.modules.user.service.UserService;
import com.doan.backend.security.FirebaseUserPrincipal;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Lazy;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

@Slf4j
@Service
public class TopicServiceImpl implements TopicService {

    private final TopicRepository topicRepository;
    private final TopicMapper topicMapper;
    private final TopicAttachmentRepository topicAttachmentRepository;
    private final CourseService courseService;
    private final UserService userService;
    private final GroupRepository groupRepository;
    private final GroupMemberRepository groupMemberRepository;
    private final RegistrationRepository registrationRepository;
    private final TopicEventPublisher eventPublisher;

    @Lazy
    @Autowired
    private RegistrationService registrationService;

    public TopicServiceImpl(TopicRepository topicRepository, TopicMapper topicMapper,
                           TopicAttachmentRepository topicAttachmentRepository,
                           CourseService courseService, UserService userService,
                           GroupRepository groupRepository, GroupMemberRepository groupMemberRepository,
                           RegistrationRepository registrationRepository,
                           TopicEventPublisher eventPublisher) {
        this.topicRepository = topicRepository;
        this.topicMapper = topicMapper;
        this.topicAttachmentRepository = topicAttachmentRepository;
        this.courseService = courseService;
        this.userService = userService;
        this.groupRepository = groupRepository;
        this.groupMemberRepository = groupMemberRepository;
        this.registrationRepository = registrationRepository;
        this.eventPublisher = eventPublisher;
    }

    @Override
    @Transactional(readOnly = true)
    public Page<TopicSummaryResponse> listByCourse(UUID courseId, String status, Boolean isCustom,
                                                   Boolean hasCapacity, String proposer,
                                                   FirebaseUserPrincipal principal, Pageable pageable) {
        // Touch the course to surface 404 if it doesn't exist (rather than empty page).
        courseService.get(courseId, principal);
        String proposerFilter = proposer == null || proposer.isBlank() ? null : proposer.trim();
        Page<TopicEntity> topics = proposerFilter == null
                ? topicRepository.searchCourseTopicsWithoutProposer(courseId, status, isCustom, hasCapacity, pageable)
                : topicRepository.searchCourseTopics(courseId, status, isCustom, hasCapacity, proposerFilter, pageable);
        List<UUID> proposingGroupIds = topics.getContent().stream()
                .map(TopicEntity::getProposingGroupId)
                .filter(java.util.Objects::nonNull)
                .distinct()
                .toList();
        Map<UUID, GroupEntity> groups = groupRepository.findAllById(proposingGroupIds).stream()
                .collect(Collectors.toMap(GroupEntity::getId, Function.identity()));
        return topics.map(topic -> toSummary(topic, groups));
    }

    @Override
    @Transactional(readOnly = true)
    public TopicResponse get(UUID id) {
        return withAttachments(topicMapper.toResponse(loadOrThrow(id)));
    }

    @Override
    @Transactional(readOnly = true)
    public TopicResponse get(UUID id, FirebaseUserPrincipal principal) {
        TopicEntity entity = loadOrThrow(id);
        courseService.get(entity.getCourseId(), principal);
        return withAttachments(topicMapper.toResponse(entity));
    }

    @Override
    @Transactional
    public TopicResponse create(UUID courseId, CreateTopicRequest request, FirebaseUserPrincipal principal) {
        validateDifficulty(request.getDifficulty());
        CourseResponse course = courseService.get(courseId, principal);

        TopicEntity entity = topicMapper.toEntity(request);
        entity.setId(UUID.randomUUID());
        entity.setCourseId(courseId);
        entity.setCurrentGroups(0);
        entity.setTechnologies(request.getTechnologies() == null ? new ArrayList<>() : request.getTechnologies());

        switch (principal.getRole()) {
            case STUDENT -> {
                if (!Boolean.TRUE.equals(course.getAllowCustomTopic())) {
                    throw new AppException(ErrorCode.TOPIC_CUSTOM_NOT_ALLOWED);
                }
                if (course.getLecturerIds() == null || course.getLecturerIds().isEmpty()) {
                    throw new AppException(ErrorCode.LECTURER_INVALID,
                            "Course has no lecturer to own a custom topic");
                }
                entity.setIsCustom(true);
                entity.setStatus(TopicStatus.PENDING);
                entity.setProposedBy(principal.getUid());
                entity.setProposingGroupId(resolveProposingGroupId(courseId, request, principal));
                entity.setLecturerId(course.getLecturerIds().get(0));
            }
            case LECTURER -> {
                if (!course.getLecturerIds().contains(principal.getUid())) {
                    throw new AppException(ErrorCode.COURSE_NOT_LECTURER);
                }
                entity.setIsCustom(false);
                entity.setStatus(TopicStatus.APPROVED);
                entity.setLecturerId(principal.getUid());
            }
            case ADMIN -> {
                String lecturerId = request.getLecturerId();
                if (lecturerId == null || !userService.isLecturer(lecturerId)) {
                    throw new AppException(ErrorCode.LECTURER_INVALID);
                }
                entity.setIsCustom(false);
                entity.setStatus(TopicStatus.APPROVED);
                entity.setLecturerId(lecturerId);
            }
            default -> throw new AppException(ErrorCode.ACCESS_DENIED);
        }

        TopicEntity saved = topicRepository.save(entity);

        if (Boolean.TRUE.equals(entity.getIsCustom()) && principal.getRole() == Role.STUDENT) {
            eventPublisher.publishProposed(saved);
        }

        return withAttachments(topicMapper.toResponse(saved));
    }

    @Override
    @Transactional
    public TopicResponse update(UUID id, UpdateTopicRequest request, FirebaseUserPrincipal principal) {
        TopicEntity entity = loadOrThrow(id);
        requireOwnerOrAdmin(principal, entity);

        if (request.getTitle() != null) entity.setTitle(request.getTitle());
        if (request.getDescription() != null) entity.setDescription(request.getDescription());
        if (request.getTechnologies() != null) entity.setTechnologies(request.getTechnologies());
        if (request.getDifficulty() != null) {
            validateDifficulty(request.getDifficulty());
            entity.setDifficulty(request.getDifficulty());
        }
        if (request.getMaxGroups() != null) {
            if (request.getMaxGroups() < entity.getCurrentGroups()) {
                throw new AppException(ErrorCode.VALIDATION_FAILED,
                        "maxGroups cannot be lower than currentGroups");
            }
            entity.setMaxGroups(request.getMaxGroups());
        }
        return withAttachments(topicMapper.toResponse(topicRepository.save(entity)));
    }

    @Override
    @Transactional
    public TopicResponse approve(UUID id, FirebaseUserPrincipal principal) {
        TopicEntity entity = loadOrThrow(id);
        if (!TopicStatus.PENDING.equals(entity.getStatus())) {
            throw new AppException(ErrorCode.TOPIC_NOT_PENDING);
        }
        requireOwnerOrAdmin(principal, entity);
        // Self-approve guard: students who submitted a custom topic must not approve it.
        if (principal.getUid().equals(entity.getProposedBy())) {
            throw new AppException(ErrorCode.ACCESS_DENIED);
        }
        entity.setStatus(TopicStatus.APPROVED);
        entity.setRejectionReason(null);
        TopicEntity saved = topicRepository.save(entity);
        if (saved.getProposingGroupId() != null) {
            registrationService.approveProposedTopic(
                    saved.getId(), saved.getProposingGroupId(), principal.getUid());
            saved = loadOrThrow(saved.getId());
        }
        eventPublisher.publishApproved(saved, principal.getUid());
        return withAttachments(topicMapper.toResponse(saved));
    }

    @Override
    @Transactional
    public TopicResponse reject(UUID id, String reason, FirebaseUserPrincipal principal) {
        TopicEntity entity = loadOrThrow(id);
        if (!TopicStatus.PENDING.equals(entity.getStatus())) {
            throw new AppException(ErrorCode.TOPIC_NOT_PENDING);
        }
        requireOwnerOrAdmin(principal, entity);
        entity.setStatus(TopicStatus.REJECTED);
        entity.setRejectionReason(reason);
        TopicEntity saved = topicRepository.save(entity);
        eventPublisher.publishRejected(saved, principal.getUid(), reason);
        return withAttachments(topicMapper.toResponse(saved));
    }

    @Override
    @Transactional
    public void delete(UUID id, String cancellationReason, FirebaseUserPrincipal principal) {
        TopicEntity entity = topicRepository.findByIdWithLock(id)
                .orElseThrow(() -> new AppException(ErrorCode.TOPIC_NOT_FOUND));
        requireOwnerOrAdmin(principal, entity);

        List<RegistrationEntity> activeRegistrations = registrationRepository.findByTopicIdAndStatusInWithLock(
                id, List.of(RegistrationStatus.PENDING, RegistrationStatus.APPROVED));
        boolean shouldNotifyGroups = !TopicStatus.REJECTED.equals(entity.getStatus())
                && !activeRegistrations.isEmpty();
        String reason = cancellationReason == null ? "" : cancellationReason.trim();
        if (shouldNotifyGroups && reason.isBlank()) {
            throw new AppException(ErrorCode.VALIDATION_FAILED,
                    "Cancellation reason is required when deleting a topic with registered groups");
        }

        Set<String> recipientIds = resolveDeletionRecipients(activeRegistrations);
        releaseApprovedGroups(activeRegistrations);
        registrationRepository.deleteAll(registrationRepository.findByTopicId(id));
        topicRepository.delete(entity);

        if (shouldNotifyGroups && !recipientIds.isEmpty()) {
            eventPublisher.publishDeleted(entity, principal.getUid(), reason, recipientIds);
        }
    }

    @Override
    @Transactional(readOnly = true)
    public boolean hasFreeCapacity(UUID topicId) {
        return topicRepository.existsWithCapacity(topicId);
    }

    // ----- helpers -------------------------------------------------------

    private TopicEntity loadOrThrow(UUID id) {
        return topicRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.TOPIC_NOT_FOUND));
    }

    private Set<String> resolveDeletionRecipients(List<RegistrationEntity> registrations) {
        Set<UUID> groupIds = new HashSet<>();
        for (RegistrationEntity registration : registrations) {
            groupIds.add(registration.getGroupId());
        }
        if (groupIds.isEmpty()) {
            return Set.of();
        }
        List<GroupMemberEntity> members = groupMemberRepository.findByGroupIdInOrderByJoinedAtAsc(
                new ArrayList<>(groupIds));
        Set<String> recipients = new HashSet<>();
        for (GroupMemberEntity member : members) {
            recipients.add(member.getUserId());
        }
        return recipients;
    }

    private void releaseApprovedGroups(List<RegistrationEntity> registrations) {
        Set<UUID> groupIds = new HashSet<>();
        for (RegistrationEntity registration : registrations) {
            if (RegistrationStatus.APPROVED.equals(registration.getStatus())) {
                groupIds.add(registration.getGroupId());
            }
        }
        for (UUID groupId : groupIds) {
            groupRepository.findById(groupId).ifPresent(group -> {
                group.setStatus(GroupStatus.FORMING);
                groupRepository.save(group);
            });
        }
    }

    private void requireOwnerOrAdmin(FirebaseUserPrincipal principal, TopicEntity entity) {
        if (principal.getRole() == Role.ADMIN) return;
        if (principal.getRole() == Role.LECTURER && principal.getUid().equals(entity.getLecturerId())) return;
        throw new AppException(ErrorCode.TOPIC_NOT_LECTURER_OWNER);
    }

    private void validateDifficulty(String difficulty) {
        if (!TopicDifficulty.isValid(difficulty)) {
            throw new AppException(ErrorCode.VALIDATION_FAILED,
                    "difficulty must be one of: easy, medium, hard");
        }
    }

    private TopicResponse withAttachments(TopicResponse response) {
        if (response.getProposingGroupId() != null) {
            groupRepository.findById(response.getProposingGroupId())
                    .ifPresent(group -> response.setProposingGroupName(group.getName()));
        }
        response.setAttachments(topicAttachmentRepository.findByTopicId(response.getId()).stream()
                .map(this::toAttachmentResponse)
                .toList());
        return response;
    }

    private TopicSummaryResponse toSummary(TopicEntity entity, Map<UUID, GroupEntity> groups) {
        TopicSummaryResponse response = topicMapper.toSummary(entity);
        GroupEntity group = groups.get(entity.getProposingGroupId());
        if (group != null) {
            response.setProposingGroupName(group.getName());
        }
        return response;
    }

    private UUID resolveProposingGroupId(UUID courseId, CreateTopicRequest request,
                                         FirebaseUserPrincipal principal) {
        UUID groupId = request.getProposingGroupId();
        GroupEntity group = groupId != null
                ? groupRepository.findById(groupId)
                        .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND))
                : groupRepository.findByMemberIdAndCourseId(principal.getUid(), courseId)
                        .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));

        if (!group.getCourseId().equals(courseId)) {
            throw new AppException(ErrorCode.TOPIC_COURSE_MISMATCH);
        }
        if (!groupMemberRepository.existsByGroupIdAndUserId(group.getId(), principal.getUid())) {
            throw new AppException(ErrorCode.NOT_GROUP_MEMBER);
        }
        if (registrationService.hasActiveRegistration(group.getId())) {
            throw new AppException(ErrorCode.REGISTRATION_ALREADY_EXISTS);
        }
        return group.getId();
    }

    private TopicAttachmentResponse toAttachmentResponse(TopicAttachmentEntity entity) {
        return TopicAttachmentResponse.builder()
                .id(entity.getId())
                .topicId(entity.getTopicId())
                .fileName(entity.getFileName())
                .downloadUrl(entity.getUrl())
                .storagePath(entity.getStoragePath())
                .fileType(entity.getFileType())
                .sizeBytes(entity.getSizeBytes())
                .uploadedBy(entity.getUploadedBy())
                .uploadedAt(entity.getUploadedAt())
                .build();
    }
}
