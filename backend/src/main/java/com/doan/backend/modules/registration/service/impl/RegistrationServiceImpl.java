package com.doan.backend.modules.registration.service.impl;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.course.service.CourseService;
import com.doan.backend.modules.group.entity.GroupEntity;
import com.doan.backend.modules.group.entity.GroupMemberEntity;
import com.doan.backend.modules.group.entity.GroupMemberRole;
import com.doan.backend.modules.group.entity.GroupStatus;
import com.doan.backend.modules.group.repository.GroupMemberRepository;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.modules.registration.dto.request.CreateRegistrationRequest;
import com.doan.backend.modules.registration.dto.request.RejectRegistrationRequest;
import com.doan.backend.modules.registration.dto.response.RegistrationResponse;
import com.doan.backend.modules.registration.entity.RegistrationEntity;
import com.doan.backend.modules.registration.entity.RegistrationStatus;
import com.doan.backend.modules.registration.event.RegistrationEventPublisher;
import com.doan.backend.modules.registration.mapper.RegistrationMapper;
import com.doan.backend.modules.registration.repository.RegistrationRepository;
import com.doan.backend.modules.registration.service.RegistrationService;
import com.doan.backend.modules.topic.entity.TopicEntity;
import com.doan.backend.modules.topic.entity.TopicStatus;
import com.doan.backend.modules.topic.repository.TopicRepository;
import com.doan.backend.security.FirebaseUserPrincipal;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class RegistrationServiceImpl implements RegistrationService {

    private final RegistrationRepository registrationRepository;
    private final RegistrationMapper registrationMapper;
    private final TopicRepository topicRepository;
    private final GroupRepository groupRepository;
    private final GroupMemberRepository groupMemberRepository;
    private final CourseService courseService;
    private final RegistrationEventPublisher eventPublisher;

    @Override
    @Transactional
    public RegistrationResponse submit(CreateRegistrationRequest request, FirebaseUserPrincipal principal) {
        GroupEntity group = groupRepository.findById(request.getGroupId())
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));

        if (!group.getLeaderId().equals(principal.getUid())) {
            throw new AppException(ErrorCode.NOT_GROUP_LEADER);
        }

        if (registrationRepository.existsActiveByGroupId(request.getGroupId())) {
            throw new AppException(ErrorCode.REGISTRATION_ALREADY_EXISTS);
        }

        TopicEntity topic = topicRepository.findByIdWithLock(request.getTopicId())
                .orElseThrow(() -> new AppException(ErrorCode.TOPIC_NOT_FOUND));

        if (!TopicStatus.APPROVED.equals(topic.getStatus())) {
            throw new AppException(ErrorCode.TOPIC_NOT_PENDING,
                    "Topic is not approved");
        }

        if (!topic.getCourseId().equals(group.getCourseId())) {
            throw new AppException(ErrorCode.TOPIC_COURSE_MISMATCH);
        }

        return createApprovedRegistration(topic, group, principal.getUid(), true);
    }

    @Override
    @Transactional(readOnly = true)
    public List<RegistrationResponse> getPendingByCourse(UUID courseId, FirebaseUserPrincipal principal) {
        if (!isAdmin(principal) && !courseService.isLecturerOfCourse(courseId, principal.getUid())) {
            throw new AppException(ErrorCode.REGISTRATION_NOT_LECTURER);
        }
        return registrationRepository.findPendingByCourseId(courseId).stream()
                .map(this::buildResponse)
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public List<RegistrationResponse> getByGroup(UUID groupId, FirebaseUserPrincipal principal) {
        if (!groupMemberRepository.existsByGroupIdAndUserId(groupId, principal.getUid())) {
            throw new AppException(ErrorCode.NOT_GROUP_MEMBER);
        }
        return registrationRepository.findActiveByGroupId(groupId)
                .map(r -> List.of(buildResponse(r)))
                .orElse(List.of());
    }

    @Override
    @Transactional
    public RegistrationResponse approve(UUID id, FirebaseUserPrincipal principal) {
        RegistrationEntity registration = registrationRepository.findByIdWithLock(id)
                .orElseThrow(() -> new AppException(ErrorCode.REGISTRATION_NOT_FOUND));

        if (!RegistrationStatus.PENDING.equals(registration.getStatus())) {
            throw new AppException(ErrorCode.REGISTRATION_NOT_PENDING);
        }

        if (!isAdmin(principal) && !courseService.isLecturerOfCourse(registration.getCourseId(), principal.getUid())) {
            throw new AppException(ErrorCode.REGISTRATION_NOT_LECTURER);
        }

        // Pessimistic lock on topic row — blocks concurrent approvals
        TopicEntity topic = topicRepository.findByIdWithLock(registration.getTopicId())
                .orElseThrow(() -> new AppException(ErrorCode.TOPIC_NOT_FOUND));

        if (topic.getCurrentGroups() >= topic.getMaxGroups()) {
            throw new AppException(ErrorCode.REGISTRATION_TOPIC_CAPACITY_FULL);
        }

        // Atomic update: registration + topic.current_groups + group.status
        topic.setCurrentGroups(topic.getCurrentGroups() + 1);
        topicRepository.save(topic);

        registration.setStatus(RegistrationStatus.APPROVED);
        registration.setReviewedBy(principal.getUid());
        registration.setReviewedAt(Instant.now());
        RegistrationEntity saved = registrationRepository.save(registration);

        GroupEntity group = groupRepository.findById(registration.getGroupId())
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));
        group.setStatus(GroupStatus.REGISTERED);
        groupRepository.save(group);

        eventPublisher.publishApproved(saved, topic, group.getLeaderId(), principal.getUid());

        log.info("Registration {} approved by {} for topic {} — topic current_groups now {}",
                id, principal.getUid(), topic.getId(), topic.getCurrentGroups());

        return buildResponse(saved);
    }

    @Override
    @Transactional
    public RegistrationResponse reject(UUID id, RejectRegistrationRequest request, FirebaseUserPrincipal principal) {
        RegistrationEntity registration = registrationRepository.findByIdWithLock(id)
                .orElseThrow(() -> new AppException(ErrorCode.REGISTRATION_NOT_FOUND));

        if (!RegistrationStatus.PENDING.equals(registration.getStatus())) {
            throw new AppException(ErrorCode.REGISTRATION_NOT_PENDING);
        }

        if (!isAdmin(principal) && !courseService.isLecturerOfCourse(registration.getCourseId(), principal.getUid())) {
            throw new AppException(ErrorCode.REGISTRATION_NOT_LECTURER);
        }

        registration.setStatus(RegistrationStatus.REJECTED);
        registration.setRejectionReason(request.getReason());
        registration.setReviewedBy(principal.getUid());
        registration.setReviewedAt(Instant.now());

        RegistrationEntity saved = registrationRepository.save(registration);

        GroupEntity group = groupRepository.findById(registration.getGroupId())
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));

        eventPublisher.publishRejected(saved, group.getLeaderId(), principal.getUid(), request.getReason());

        return buildResponse(saved);
    }

    @Override
    @Transactional
    public RegistrationResponse cancel(UUID id, FirebaseUserPrincipal principal) {
        RegistrationEntity registration = registrationRepository.findByIdWithLock(id)
                .orElseThrow(() -> new AppException(ErrorCode.REGISTRATION_NOT_FOUND));

        if (!RegistrationStatus.PENDING.equals(registration.getStatus())) {
            throw new AppException(ErrorCode.REGISTRATION_NOT_PENDING);
        }

        GroupEntity group = groupRepository.findById(registration.getGroupId())
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));
        if (!isAdmin(principal) && !group.getLeaderId().equals(principal.getUid())) {
            throw new AppException(ErrorCode.NOT_GROUP_LEADER);
        }

        registration.setStatus(RegistrationStatus.CANCELLED);
        registration.setReviewedBy(principal.getUid());
        registration.setReviewedAt(Instant.now());
        return buildResponse(registrationRepository.save(registration));
    }

    @Override
    @Transactional
    public RegistrationResponse approveProposedTopic(UUID topicId, UUID groupId, String reviewedBy) {
        GroupEntity group = groupRepository.findById(groupId)
                .orElseThrow(() -> new AppException(ErrorCode.GROUP_NOT_FOUND));

        if (registrationRepository.existsActiveByGroupId(groupId)) {
            throw new AppException(ErrorCode.REGISTRATION_ALREADY_EXISTS);
        }

        TopicEntity topic = topicRepository.findByIdWithLock(topicId)
                .orElseThrow(() -> new AppException(ErrorCode.TOPIC_NOT_FOUND));

        if (!TopicStatus.APPROVED.equals(topic.getStatus())) {
            throw new AppException(ErrorCode.TOPIC_NOT_PENDING, "Topic is not approved");
        }

        if (!topic.getCourseId().equals(group.getCourseId())) {
            throw new AppException(ErrorCode.TOPIC_COURSE_MISMATCH);
        }

        return createApprovedRegistration(topic, group, reviewedBy, false);
    }

    private RegistrationResponse createApprovedRegistration(TopicEntity topic, GroupEntity group,
                                                            String reviewedBy, boolean publishApprovedEvent) {
        if (topic.getCurrentGroups() >= topic.getMaxGroups()) {
            throw new AppException(ErrorCode.REGISTRATION_TOPIC_CAPACITY_FULL);
        }

        Instant now = Instant.now();
        topic.setCurrentGroups(topic.getCurrentGroups() + 1);
        topicRepository.save(topic);

        RegistrationEntity entity = RegistrationEntity.builder()
                .id(UUID.randomUUID())
                .groupId(group.getId())
                .topicId(topic.getId())
                .courseId(group.getCourseId())
                .status(RegistrationStatus.APPROVED)
                .reviewedBy(reviewedBy)
                .submittedAt(now)
                .reviewedAt(now)
                .build();

        try {
            RegistrationEntity saved = registrationRepository.saveAndFlush(entity);
            group.setStatus(GroupStatus.REGISTERED);
            groupRepository.save(group);
            if (publishApprovedEvent) {
                eventPublisher.publishApproved(saved, topic, group.getLeaderId(), reviewedBy);
            }
            return buildResponse(saved);
        } catch (DataIntegrityViolationException ex) {
            throw new AppException(ErrorCode.REGISTRATION_ALREADY_EXISTS);
        }
    }

    @Override
    @Transactional(readOnly = true)
    public boolean hasActiveRegistration(UUID groupId) {
        return registrationRepository.existsActiveByGroupId(groupId);
    }

    @Override
    @Transactional(readOnly = true)
    public boolean existsActiveByTopic(UUID topicId) {
        return !registrationRepository.findByTopicIdAndStatusIn(
                topicId, List.of("pending", "approved")).isEmpty();
    }

    // ----- helpers -----

    private RegistrationResponse buildResponse(RegistrationEntity entity) {
        RegistrationResponse resp = registrationMapper.toResponse(entity);

        groupRepository.findById(entity.getGroupId())
                .ifPresent(g -> resp.setGroupName(g.getName()));

        topicRepository.findById(entity.getTopicId())
                .ifPresent(t -> resp.setTopicTitle(t.getTitle()));

        return resp;
    }

    private boolean isAdmin(FirebaseUserPrincipal principal) {
        return Role.ADMIN.equals(principal.getRole());
    }
}
