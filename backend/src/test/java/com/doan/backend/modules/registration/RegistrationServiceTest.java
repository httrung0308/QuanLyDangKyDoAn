package com.doan.backend.modules.registration;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.course.service.CourseService;
import com.doan.backend.modules.group.entity.GroupEntity;
import com.doan.backend.modules.group.entity.GroupStatus;
import com.doan.backend.modules.group.repository.GroupMemberRepository;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.modules.registration.dto.response.RegistrationResponse;
import com.doan.backend.modules.registration.dto.request.CreateRegistrationRequest;
import com.doan.backend.modules.registration.entity.RegistrationEntity;
import com.doan.backend.modules.registration.entity.RegistrationStatus;
import com.doan.backend.modules.registration.event.RegistrationEventPublisher;
import com.doan.backend.modules.registration.mapper.RegistrationMapper;
import com.doan.backend.modules.registration.repository.RegistrationRepository;
import com.doan.backend.modules.registration.service.impl.RegistrationServiceImpl;
import com.doan.backend.modules.topic.repository.TopicRepository;
import com.doan.backend.modules.topic.entity.TopicEntity;
import com.doan.backend.modules.topic.service.TopicService;
import com.doan.backend.security.FirebaseUserPrincipal;
import org.springframework.dao.DataIntegrityViolationException;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class RegistrationServiceTest {

    @Mock
    private RegistrationRepository registrationRepository;
    @Mock
    private RegistrationMapper registrationMapper;
    @Mock
    private TopicRepository topicRepository;
    @Mock
    private GroupRepository groupRepository;
    @Mock
    private GroupMemberRepository groupMemberRepository;
    @Mock
    private TopicService topicService;
    @Mock
    private CourseService courseService;
    @Mock
    private RegistrationEventPublisher eventPublisher;

    @InjectMocks
    private RegistrationServiceImpl registrationService;

    private UUID registrationId;
    private UUID groupId;
    private UUID topicId;
    private UUID courseId;
    private String leaderId;
    private String memberId;

    @BeforeEach
    void setUp() {
        registrationId = UUID.randomUUID();
        groupId = UUID.randomUUID();
        topicId = UUID.randomUUID();
        courseId = UUID.randomUUID();
        leaderId = "leader";
        memberId = "member";
    }

    @Test
    void cancel_asLeader_cancelsPendingRegistration() {
        RegistrationEntity registration = pendingRegistration();
        GroupEntity group = GroupEntity.builder().id(groupId).leaderId(leaderId).build();
        FirebaseUserPrincipal principal = new FirebaseUserPrincipal(leaderId, "leader@test.com", Role.STUDENT);

        when(registrationRepository.findByIdWithLock(registrationId)).thenReturn(Optional.of(registration));
        when(groupRepository.findById(groupId)).thenReturn(Optional.of(group));
        when(registrationRepository.save(any(RegistrationEntity.class))).thenAnswer(inv -> inv.getArgument(0));
        when(registrationMapper.toResponse(any(RegistrationEntity.class))).thenReturn(
                RegistrationResponse.builder().id(registrationId).status(RegistrationStatus.CANCELLED).build());

        RegistrationResponse response = registrationService.cancel(registrationId, principal);

        assertThat(response.getStatus()).isEqualTo(RegistrationStatus.CANCELLED);
        assertThat(registration.getStatus()).isEqualTo(RegistrationStatus.CANCELLED);
        assertThat(registration.getReviewedBy()).isEqualTo(leaderId);
        assertThat(registration.getReviewedAt()).isNotNull();
        verify(registrationRepository).save(registration);
    }

    @Test
    void cancel_approvedRegistration_throwsNotPending() {
        RegistrationEntity registration = pendingRegistration();
        registration.setStatus(RegistrationStatus.APPROVED);
        FirebaseUserPrincipal principal = new FirebaseUserPrincipal(leaderId, "leader@test.com", Role.STUDENT);
        when(registrationRepository.findByIdWithLock(registrationId)).thenReturn(Optional.of(registration));

        assertThatThrownBy(() -> registrationService.cancel(registrationId, principal))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.REGISTRATION_NOT_PENDING));
    }

    @Test
    void cancel_nonLeader_throwsNotLeader() {
        RegistrationEntity registration = pendingRegistration();
        GroupEntity group = GroupEntity.builder().id(groupId).leaderId(leaderId).build();
        FirebaseUserPrincipal principal = new FirebaseUserPrincipal(memberId, "member@test.com", Role.STUDENT);

        when(registrationRepository.findByIdWithLock(registrationId)).thenReturn(Optional.of(registration));
        when(groupRepository.findById(groupId)).thenReturn(Optional.of(group));

        assertThatThrownBy(() -> registrationService.cancel(registrationId, principal))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.NOT_GROUP_LEADER));
    }

    @Test
    void cancel_asAdmin_cancelsPendingRegistration() {
        RegistrationEntity registration = pendingRegistration();
        GroupEntity group = GroupEntity.builder().id(groupId).leaderId(leaderId).build();
        FirebaseUserPrincipal principal = new FirebaseUserPrincipal("admin", "admin@test.com", Role.ADMIN);

        when(registrationRepository.findByIdWithLock(registrationId)).thenReturn(Optional.of(registration));
        when(groupRepository.findById(groupId)).thenReturn(Optional.of(group));
        when(registrationRepository.save(any(RegistrationEntity.class))).thenAnswer(inv -> inv.getArgument(0));
        when(registrationMapper.toResponse(any(RegistrationEntity.class))).thenReturn(
                RegistrationResponse.builder().id(registrationId).status(RegistrationStatus.CANCELLED).build());

        RegistrationResponse response = registrationService.cancel(registrationId, principal);

        assertThat(response.getStatus()).isEqualTo(RegistrationStatus.CANCELLED);
        assertThat(registration.getReviewedBy()).isEqualTo("admin");
        verify(registrationRepository).save(registration);
    }

    @Test
    void submit_duplicateActiveRegistrationRace_throwsAlreadyExists() {
        CreateRegistrationRequest request = CreateRegistrationRequest.builder()
                .groupId(groupId)
                .topicId(topicId)
                .build();
        GroupEntity group = GroupEntity.builder()
                .id(groupId)
                .leaderId(leaderId)
                .courseId(courseId)
                .build();
        TopicEntity topic = TopicEntity.builder()
                .id(topicId)
                .courseId(courseId)
                .status("approved")
                .currentGroups(0)
                .maxGroups(1)
                .build();
        FirebaseUserPrincipal principal = new FirebaseUserPrincipal(leaderId, "leader@test.com", Role.STUDENT);

        when(groupRepository.findById(groupId)).thenReturn(Optional.of(group));
        when(registrationRepository.existsActiveByGroupId(groupId)).thenReturn(false);
        when(topicRepository.findByIdWithLock(topicId)).thenReturn(Optional.of(topic));
        when(topicRepository.save(topic)).thenReturn(topic);
        when(registrationRepository.saveAndFlush(any(RegistrationEntity.class)))
                .thenThrow(new DataIntegrityViolationException("duplicate active registration"));

        assertThatThrownBy(() -> registrationService.submit(request, principal))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.REGISTRATION_ALREADY_EXISTS));
    }

    @Test
    void submit_availableTopic_approvesImmediatelyAndReservesSlot() {
        CreateRegistrationRequest request = CreateRegistrationRequest.builder()
                .groupId(groupId)
                .topicId(topicId)
                .build();
        GroupEntity group = GroupEntity.builder()
                .id(groupId)
                .leaderId(leaderId)
                .courseId(courseId)
                .status(GroupStatus.FORMING)
                .build();
        TopicEntity topic = TopicEntity.builder()
                .id(topicId)
                .courseId(courseId)
                .status("approved")
                .currentGroups(0)
                .maxGroups(1)
                .title("Available topic")
                .build();
        FirebaseUserPrincipal principal = new FirebaseUserPrincipal(leaderId, "leader@test.com", Role.STUDENT);

        when(groupRepository.findById(groupId)).thenReturn(Optional.of(group));
        when(registrationRepository.existsActiveByGroupId(groupId)).thenReturn(false);
        when(topicRepository.findByIdWithLock(topicId)).thenReturn(Optional.of(topic));
        when(topicRepository.save(topic)).thenReturn(topic);
        when(registrationRepository.saveAndFlush(any(RegistrationEntity.class)))
                .thenAnswer(inv -> inv.getArgument(0));
        when(registrationMapper.toResponse(any(RegistrationEntity.class)))
                .thenReturn(RegistrationResponse.builder()
                        .id(registrationId)
                        .status(RegistrationStatus.APPROVED)
                        .build());
        when(topicRepository.findById(topicId)).thenReturn(Optional.of(topic));

        RegistrationResponse response = registrationService.submit(request, principal);

        assertThat(response.getStatus()).isEqualTo(RegistrationStatus.APPROVED);
        assertThat(topic.getCurrentGroups()).isEqualTo(1);
        assertThat(group.getStatus()).isEqualTo(GroupStatus.REGISTERED);
        verify(topicRepository).findByIdWithLock(topicId);
        verify(eventPublisher).publishApproved(
                any(RegistrationEntity.class), eq(topic), eq(leaderId), eq(leaderId));
        verify(topicService, never()).hasFreeCapacity(any());
    }

    @Test
    void approveProposedTopic_createsApprovedRegistrationAndRegistersGroupWithoutDuplicateNotification() {
        GroupEntity group = GroupEntity.builder()
                .id(groupId)
                .leaderId(leaderId)
                .courseId(courseId)
                .status(GroupStatus.FORMING)
                .build();
        TopicEntity topic = TopicEntity.builder()
                .id(topicId)
                .courseId(courseId)
                .status(RegistrationStatus.APPROVED)
                .currentGroups(0)
                .maxGroups(1)
                .title("Custom topic")
                .build();

        when(groupRepository.findById(groupId)).thenReturn(Optional.of(group));
        when(registrationRepository.existsActiveByGroupId(groupId)).thenReturn(false);
        when(topicRepository.findByIdWithLock(topicId)).thenReturn(Optional.of(topic));
        when(topicRepository.save(topic)).thenReturn(topic);
        when(registrationRepository.saveAndFlush(any(RegistrationEntity.class)))
                .thenAnswer(inv -> inv.getArgument(0));
        when(registrationMapper.toResponse(any(RegistrationEntity.class)))
                .thenReturn(RegistrationResponse.builder()
                        .id(registrationId)
                        .status(RegistrationStatus.APPROVED)
                        .build());
        when(topicRepository.findById(topicId)).thenReturn(Optional.of(topic));

        RegistrationResponse response = registrationService.approveProposedTopic(
                topicId, groupId, "lecturer");

        assertThat(response.getStatus()).isEqualTo(RegistrationStatus.APPROVED);
        assertThat(topic.getCurrentGroups()).isEqualTo(1);
        assertThat(group.getStatus()).isEqualTo(GroupStatus.REGISTERED);
        verify(groupRepository).save(group);
        verify(eventPublisher, never()).publishApproved(
                any(RegistrationEntity.class), eq(topic), eq(leaderId), eq("lecturer"));
    }

    private RegistrationEntity pendingRegistration() {
        return RegistrationEntity.builder()
                .id(registrationId)
                .groupId(groupId)
                .topicId(topicId)
                .courseId(courseId)
                .status(RegistrationStatus.PENDING)
                .build();
    }
}
