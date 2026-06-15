package com.doan.backend.modules.topic;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.course.service.CourseService;
import com.doan.backend.modules.course.dto.response.CourseResponse;
import com.doan.backend.modules.group.entity.GroupEntity;
import com.doan.backend.modules.group.entity.GroupMemberEntity;
import com.doan.backend.modules.group.entity.GroupStatus;
import com.doan.backend.modules.group.repository.GroupMemberRepository;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.modules.registration.entity.RegistrationEntity;
import com.doan.backend.modules.registration.entity.RegistrationStatus;
import com.doan.backend.modules.registration.repository.RegistrationRepository;
import com.doan.backend.modules.topic.entity.TopicEntity;
import com.doan.backend.modules.topic.entity.TopicDifficulty;
import com.doan.backend.modules.topic.entity.TopicStatus;
import com.doan.backend.modules.topic.dto.request.CreateTopicRequest;
import com.doan.backend.modules.topic.dto.response.TopicResponse;
import com.doan.backend.modules.topic.event.TopicEventPublisher;
import com.doan.backend.modules.topic.mapper.TopicMapper;
import com.doan.backend.modules.topic.repository.TopicAttachmentRepository;
import com.doan.backend.modules.topic.repository.TopicRepository;
import com.doan.backend.modules.topic.service.impl.TopicServiceImpl;
import com.doan.backend.modules.user.service.UserService;
import com.doan.backend.security.FirebaseUserPrincipal;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;

import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.ArgumentMatchers.argThat;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class TopicServiceImplTest {

    @Mock
    private TopicRepository topicRepository;
    @Mock
    private TopicMapper topicMapper;
    @Mock
    private TopicAttachmentRepository topicAttachmentRepository;
    @Mock
    private CourseService courseService;
    @Mock
    private UserService userService;
    @Mock
    private GroupRepository groupRepository;
    @Mock
    private GroupMemberRepository groupMemberRepository;
    @Mock
    private RegistrationRepository registrationRepository;
    @Mock
    private TopicEventPublisher eventPublisher;

    private TopicServiceImpl topicService;
    private UUID topicId;
    private UUID groupId;
    private TopicEntity topic;
    private FirebaseUserPrincipal lecturer;

    @BeforeEach
    void setUp() {
        topicId = UUID.randomUUID();
        groupId = UUID.randomUUID();
        topic = TopicEntity.builder()
                .id(topicId)
                .title("Topic A")
                .lecturerId("lecturer-1")
                .status(TopicStatus.APPROVED)
                .build();
        lecturer = new FirebaseUserPrincipal("lecturer-1", "lecturer@test.com", Role.LECTURER);
        topicService = new TopicServiceImpl(
                topicRepository,
                topicMapper,
                topicAttachmentRepository,
                courseService,
                userService,
                groupRepository,
                groupMemberRepository,
                registrationRepository,
                eventPublisher);
    }

    @Test
    void create_lecturerTopic_isApprovedImmediately() {
        UUID courseId = UUID.randomUUID();
        CreateTopicRequest request = topicRequest();
        TopicEntity entity = TopicEntity.builder().build();
        TopicResponse response = TopicResponse.builder().id(topicId).build();
        when(courseService.get(courseId, lecturer)).thenReturn(CourseResponse.builder()
                .lecturerIds(List.of("lecturer-1"))
                .build());
        when(topicMapper.toEntity(request)).thenReturn(entity);
        when(topicRepository.save(entity)).thenReturn(entity);
        when(topicMapper.toResponse(entity)).thenReturn(response);
        when(topicAttachmentRepository.findByTopicId(topicId)).thenReturn(List.of());

        topicService.create(courseId, request, lecturer);

        assertThat(entity.getStatus()).isEqualTo(TopicStatus.APPROVED);
        assertThat(entity.getIsCustom()).isFalse();
        assertThat(entity.getLecturerId()).isEqualTo("lecturer-1");
        verify(eventPublisher, never()).publishProposed(entity);
    }

    @Test
    void create_adminTopic_isApprovedImmediatelyForSelectedLecturer() {
        UUID courseId = UUID.randomUUID();
        CreateTopicRequest request = topicRequest();
        request.setLecturerId("lecturer-2");
        TopicEntity entity = TopicEntity.builder().build();
        TopicResponse response = TopicResponse.builder().id(topicId).build();
        FirebaseUserPrincipal admin = new FirebaseUserPrincipal("admin", "admin@test.com", Role.ADMIN);
        when(courseService.get(courseId, admin)).thenReturn(CourseResponse.builder().build());
        when(userService.isLecturer("lecturer-2")).thenReturn(true);
        when(topicMapper.toEntity(request)).thenReturn(entity);
        when(topicRepository.save(entity)).thenReturn(entity);
        when(topicMapper.toResponse(entity)).thenReturn(response);
        when(topicAttachmentRepository.findByTopicId(topicId)).thenReturn(List.of());

        topicService.create(courseId, request, admin);

        assertThat(entity.getStatus()).isEqualTo(TopicStatus.APPROVED);
        assertThat(entity.getLecturerId()).isEqualTo("lecturer-2");
    }

    @Test
    void listByCourse_batchesProposingGroupNamesForPagedRows() {
        UUID courseId = UUID.randomUUID();
        TopicEntity first = TopicEntity.builder().id(UUID.randomUUID()).courseId(courseId).proposingGroupId(groupId).build();
        UUID secondGroupId = UUID.randomUUID();
        TopicEntity second = TopicEntity.builder().id(UUID.randomUUID()).courseId(courseId).proposingGroupId(secondGroupId).build();
        var firstSummary = com.doan.backend.modules.topic.dto.response.TopicSummaryResponse.builder().id(first.getId()).build();
        var secondSummary = com.doan.backend.modules.topic.dto.response.TopicSummaryResponse.builder().id(second.getId()).build();
        var page = PageRequest.of(0, 20);
        when(topicRepository.searchCourseTopics(courseId, "pending", true, true, "Team", page))
                .thenReturn(new PageImpl<>(List.of(first, second), page, 2));
        when(topicMapper.toSummary(first)).thenReturn(firstSummary);
        when(topicMapper.toSummary(second)).thenReturn(secondSummary);
        when(groupRepository.findAllById(List.of(groupId, secondGroupId))).thenReturn(List.of(
                GroupEntity.builder().id(groupId).name("Alpha").build(),
                GroupEntity.builder().id(secondGroupId).name("Beta").build()));

        var result = topicService.listByCourse(courseId, "pending", true, true, " Team ", lecturer, page);

        assertThat(result.getContent()).extracting("proposingGroupName").containsExactly("Alpha", "Beta");
        verify(groupRepository, never()).findById(groupId);
        verify(groupRepository, never()).findById(secondGroupId);
    }

    @Test
    void listByCourse_usesQueryWithoutProposerWhenFilterBlank() {
        UUID courseId = UUID.randomUUID();
        var page = PageRequest.of(0, 20);
        when(topicRepository.searchCourseTopicsWithoutProposer(courseId, null, null, null, page))
                .thenReturn(Page.empty(page));

        topicService.listByCourse(courseId, null, null, null, "   ", lecturer, page);

        verify(topicRepository).searchCourseTopicsWithoutProposer(courseId, null, null, null, page);
        verify(topicRepository, never()).searchCourseTopics(
                any(), any(), any(), any(), any(), any());
    }

    @Test
    void delete_registeredTopic_requiresCancellationReason() {
        when(topicRepository.findByIdWithLock(topicId)).thenReturn(Optional.of(topic));
        when(registrationRepository.findByTopicIdAndStatusInWithLock(eq(topicId), anyList()))
                .thenReturn(List.of(approvedRegistration()));

        assertThatThrownBy(() -> topicService.delete(topicId, "   ", lecturer))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.VALIDATION_FAILED));

        verify(topicRepository, never()).delete(topic);
        verify(eventPublisher, never()).publishDeleted(eq(topic), eq("lecturer-1"), eq(""),
                org.mockito.ArgumentMatchers.<Set<String>>any());
    }

    @Test
    void delete_registeredTopic_releasesGroupDeletesRegistrationsAndPublishesNotificationEvent() {
        RegistrationEntity registration = approvedRegistration();
        GroupEntity group = GroupEntity.builder()
                .id(groupId)
                .status(GroupStatus.REGISTERED)
                .build();
        GroupMemberEntity leader = GroupMemberEntity.builder()
                .groupId(groupId)
                .userId("leader-1")
                .build();
        GroupMemberEntity member = GroupMemberEntity.builder()
                .groupId(groupId)
                .userId("member-1")
                .build();

        when(topicRepository.findByIdWithLock(topicId)).thenReturn(Optional.of(topic));
        when(registrationRepository.findByTopicIdAndStatusInWithLock(eq(topicId), anyList()))
                .thenReturn(List.of(registration));
        when(groupMemberRepository.findByGroupIdInOrderByJoinedAtAsc(anyList()))
                .thenReturn(List.of(leader, member));
        when(groupRepository.findById(groupId)).thenReturn(Optional.of(group));
        when(registrationRepository.findByTopicId(topicId)).thenReturn(List.of(registration));

        topicService.delete(topicId, "Đổi phạm vi đồ án", lecturer);

        assertThat(group.getStatus()).isEqualTo(GroupStatus.FORMING);
        verify(groupRepository).save(group);
        verify(registrationRepository).deleteAll(List.of(registration));
        verify(topicRepository).delete(topic);
        verify(eventPublisher).publishDeleted(eq(topic), eq("lecturer-1"), eq("Đổi phạm vi đồ án"),
                argThat(recipients -> recipients.containsAll(Set.of("leader-1", "member-1"))));
    }

    @Test
    void delete_rejectedTopic_deletesWithoutNewNotification() {
        topic.setStatus(TopicStatus.REJECTED);
        when(topicRepository.findByIdWithLock(topicId)).thenReturn(Optional.of(topic));
        when(registrationRepository.findByTopicIdAndStatusInWithLock(eq(topicId), anyList()))
                .thenReturn(List.of());
        when(registrationRepository.findByTopicId(topicId)).thenReturn(List.of());

        topicService.delete(topicId, null, lecturer);

        verify(topicRepository).delete(topic);
        verify(eventPublisher, never()).publishDeleted(eq(topic), eq("lecturer-1"), eq(""),
                org.mockito.ArgumentMatchers.<Set<String>>any());
    }

    private RegistrationEntity approvedRegistration() {
        return RegistrationEntity.builder()
                .id(UUID.randomUUID())
                .topicId(topicId)
                .groupId(groupId)
                .status(RegistrationStatus.APPROVED)
                .build();
    }

    private CreateTopicRequest topicRequest() {
        return CreateTopicRequest.builder()
                .title("Contract topic")
                .difficulty(TopicDifficulty.MEDIUM)
                .maxGroups(1)
                .build();
    }
}
