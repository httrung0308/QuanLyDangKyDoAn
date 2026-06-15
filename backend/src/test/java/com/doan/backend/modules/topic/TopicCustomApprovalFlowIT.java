package com.doan.backend.modules.topic;

import com.doan.backend.IntegrationTestBase;
import com.doan.backend.common.enums.Role;
import com.doan.backend.modules.course.dto.request.CreateCourseRequest;
import com.doan.backend.modules.group.dto.request.CreateGroupRequest;
import com.doan.backend.modules.topic.dto.request.CreateTopicRequest;
import com.doan.backend.modules.topic.entity.TopicDifficulty;
import com.doan.backend.modules.user.dto.request.RegisterUserRequest;
import com.doan.backend.modules.user.entity.UserEntity;
import com.doan.backend.modules.user.repository.UserRepository;
import com.google.firebase.auth.FirebaseToken;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MvcResult;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class TopicCustomApprovalFlowIT extends IntegrationTestBase {

    private static final String ADMIN_UID = "custom-admin";
    private static final String LECTURER_UID = "custom-lecturer";
    private static final String STUDENT_UID = "custom-student";

    @Autowired
    private UserRepository userRepository;

    private UUID groupId;
    private UUID topicId;
    private UUID courseId;

    @BeforeEach
    void setUp() throws Exception {
        seedStaff(ADMIN_UID, "custom-admin@test.com", Role.ADMIN, "CMS Admin");
        seedStaff(LECTURER_UID, "custom-lecturer@test.com", Role.LECTURER, "CMS Lecturer");
        registerStudent();

        mockToken(ADMIN_UID, "custom-admin@test.com");
        CreateCourseRequest course = CreateCourseRequest.builder()
                .name("Custom Topics")
                .code("CT-" + UUID.randomUUID().toString().substring(0, 8))
                .semester("Spring")
                .academicYear("2025-2026")
                .faculty("Computer Science")
                .allowCustomTopic(true)
                .lecturerIds(List.of(LECTURER_UID))
                .enrolledMssv(List.of("2605250001"))
                .build();
        MvcResult courseResult = mockMvc.perform(post("/api/v1/courses")
                        .header("Authorization", "Bearer token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(course)))
                .andExpect(status().isCreated())
                .andReturn();
        courseId = UUID.fromString(objectMapper.readTree(courseResult.getResponse().getContentAsString())
                .get("data").get("id").asText());

        mockToken(STUDENT_UID, "custom-student@test.com");
        MvcResult groupResult = mockMvc.perform(post("/api/v1/groups")
                        .header("Authorization", "Bearer token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(CreateGroupRequest.builder()
                                .name("Proposal Team")
                                .courseId(courseId)
                                .build())))
                .andExpect(status().isOk())
                .andReturn();
        groupId = UUID.fromString(objectMapper.readTree(groupResult.getResponse().getContentAsString())
                .get("data").get("id").asText());

        CreateTopicRequest proposal = CreateTopicRequest.builder()
                .title("Student-defined workflow")
                .description("Approval must bind this group automatically.")
                .difficulty(TopicDifficulty.MEDIUM)
                .maxGroups(1)
                .proposingGroupId(groupId)
                .build();
        MvcResult topicResult = mockMvc.perform(post("/api/v1/courses/" + courseId + "/topics")
                        .header("Authorization", "Bearer token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(proposal)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.status").value("pending"))
                .andReturn();
        topicId = UUID.fromString(objectMapper.readTree(topicResult.getResponse().getContentAsString())
                .get("data").get("id").asText());
    }

    @Test
    void lecturerApproval_autoRegistersProposingGroupExactlyOnce() throws Exception {
        mockToken(LECTURER_UID, "custom-lecturer@test.com");
        mockMvc.perform(patch("/api/v1/topics/" + topicId + "/approve")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("approved"))
                .andExpect(jsonPath("$.data.currentGroups").value(1));

        mockMvc.perform(patch("/api/v1/topics/" + topicId + "/approve")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("TOPIC_NOT_PENDING"));

        mockToken(STUDENT_UID, "custom-student@test.com");
        mockMvc.perform(get("/api/v1/groups/" + groupId)
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("registered"));
        mockMvc.perform(get("/api/v1/groups/" + groupId + "/registrations")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.length()").value(1))
                .andExpect(jsonPath("$.data[0].status").value("approved"));
    }

    @Test
    void nonOwningLecturer_cannotApproveCustomTopic() throws Exception {
        seedStaff("unrelated-lecturer", "other-lecturer@test.com", Role.LECTURER, "Other Lecturer");
        mockToken("unrelated-lecturer", "other-lecturer@test.com");

        mockMvc.perform(patch("/api/v1/topics/" + topicId + "/approve")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value("TOPIC_NOT_LECTURER_OWNER"));
    }

    @Test
    void admin_canApproveCustomTopic() throws Exception {
        mockToken(ADMIN_UID, "custom-admin@test.com");

        mockMvc.perform(patch("/api/v1/topics/" + topicId + "/approve")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("approved"));
    }

    @Test
    void lecturer_canPageAndFilterPendingCustomTopicsByCapacityAndProposer() throws Exception {
        mockToken(LECTURER_UID, "custom-lecturer@test.com");

        mockMvc.perform(get("/api/v1/courses/" + courseId + "/topics")
                        .param("status", "pending")
                        .param("isCustom", "true")
                        .param("hasCapacity", "true")
                        .param("proposer", "Proposal")
                        .param("page", "0")
                        .param("size", "10")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.items.length()").value(1))
                .andExpect(jsonPath("$.data.items[0].proposingGroupName").value("Proposal Team"));
    }

    @Test
    void lecturer_canPageTopicsWithoutProposerFilter() throws Exception {
        mockToken(LECTURER_UID, "custom-lecturer@test.com");

        mockMvc.perform(get("/api/v1/courses/" + courseId + "/topics")
                        .param("page", "0")
                        .param("size", "10")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.items.length()").value(1))
                .andExpect(jsonPath("$.data.items[0].proposingGroupName").value("Proposal Team"));
    }

    private void registerStudent() throws Exception {
        if (userRepository.existsById(STUDENT_UID)) return;
        mockToken(STUDENT_UID, "custom-student@test.com");
        RegisterUserRequest request = RegisterUserRequest.builder()
                .mssv("2605250001")
                .displayName("Custom Student")
                .dob(LocalDate.of(2003, 1, 1))
                .faculty("Computer Science")
                .className("K63")
                .academicYear("2022-2026")
                .idToken("token")
                .build();
        mockMvc.perform(post("/api/v1/users/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk());
    }

    private void seedStaff(String uid, String email, Role role, String name) {
        if (userRepository.existsById(uid)) return;
        userRepository.save(UserEntity.builder()
                .id(uid)
                .email(email)
                .displayName(name)
                .role(role)
                .faculty("Computer Science")
                .isActive(true)
                .mustChangePassword(false)
                .build());
    }

    private void mockToken(String uid, String email) {
        try {
            FirebaseToken token = Mockito.mock(FirebaseToken.class);
            when(token.getUid()).thenReturn(uid);
            when(token.getEmail()).thenReturn(email);
            when(firebaseAuth.verifyIdToken(anyString())).thenReturn(token);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }
}
