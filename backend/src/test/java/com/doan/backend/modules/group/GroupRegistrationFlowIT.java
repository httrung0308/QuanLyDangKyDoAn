package com.doan.backend.modules.group;

import com.doan.backend.IntegrationTestBase;
import com.doan.backend.common.enums.Role;
import com.doan.backend.modules.group.dto.request.CreateGroupRequest;
import com.doan.backend.modules.group.dto.request.JoinByCodeRequest;
import com.doan.backend.modules.registration.dto.request.CreateRegistrationRequest;
import com.doan.backend.modules.registration.dto.response.RegistrationResponse;
import com.doan.backend.modules.user.entity.UserEntity;
import com.doan.backend.modules.user.repository.UserRepository;
import com.google.firebase.auth.FirebaseToken;
import org.springframework.beans.factory.annotation.Autowired;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MvcResult;

import java.time.LocalDate;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

class GroupRegistrationFlowIT extends IntegrationTestBase {

    private static final String ADMIN_UID = "admin-uid-001";
    private static final String GV_UID = "lecturer-uid-001";
    private static final String SV1_UID = "student-uid-001";
    private static final String SV2_UID = "student-uid-002";
    private static final String SV3_UID = "student-uid-003";

    private UUID courseId;
    private UUID topicId;

    @Autowired
    private UserRepository userRepository;

    private void mockUid(String uid, String email) {
        try {
            FirebaseToken mockToken = Mockito.mock(FirebaseToken.class);
            when(mockToken.getUid()).thenReturn(uid);
            when(mockToken.getEmail()).thenReturn(email);
            when(firebaseAuth.verifyIdToken(anyString())).thenReturn(mockToken);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    private void registerStudent(String uid, String email, String mssv, String name) throws Exception {
        if (userRepository.existsById(uid)) return;
        mockUid(uid, email);
        var request = new com.doan.backend.modules.user.dto.request.RegisterUserRequest();
        request.setMssv(mssv);
        request.setDisplayName(name);
        request.setDob(LocalDate.of(2002, 1, 1));
        request.setFaculty("Computer Science");
        request.setClassName("K63");
        request.setAcademicYear("2020-2024");
        request.setIdToken("token");

        mockMvc.perform(post("/api/v1/users/register")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk());
    }

    private String createGroup(String uid, UUID courseId, String name) throws Exception {
        CreateGroupRequest req = new CreateGroupRequest();
        req.setName(name);
        req.setCourseId(courseId);

        MvcResult result = mockMvc.perform(post("/api/v1/groups")
                .header("Authorization", "Bearer token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isOk())
                .andReturn();

        String resp = result.getResponse().getContentAsString();
        return objectMapper.readTree(resp).get("data").get("id").asText();
    }

    private void joinGroup(String uid, String inviteCode) throws Exception {
        JoinByCodeRequest req = new JoinByCodeRequest();
        req.setInviteCode(inviteCode);

        mockMvc.perform(post("/api/v1/groups/join")
                .header("Authorization", "Bearer token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isOk());
    }

    private void submitRegistration(String uid, UUID groupId, UUID topicId) throws Exception {
        CreateRegistrationRequest req = new CreateRegistrationRequest();
        req.setGroupId(groupId);
        req.setTopicId(topicId);

        mockMvc.perform(post("/api/v1/registrations")
                .header("Authorization", "Bearer token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isOk());
    }

    @BeforeEach
    void seedData() throws Exception {
        seedStaff(ADMIN_UID, "admin@test.com", Role.ADMIN, "System Admin");
        seedStaff(GV_UID, "gv@test.com", Role.LECTURER, "Lecturer One");
        registerStudent(SV1_UID, "sv1@test.com", "2101000001", "Student One");
        registerStudent(SV2_UID, "sv2@test.com", "2101000002", "Student Two");
        registerStudent(SV3_UID, "sv3@test.com", "2101000003", "Student Three");
    }

    @Test
    void full_flow_register_topic_assigns_immediately() throws Exception {
        // Admin creates course and assigns lecturer.
        mockUid(ADMIN_UID, "admin@test.com");
        var courseReq = new com.doan.backend.modules.course.dto.request.CreateCourseRequest();
        courseReq.setName("Software Engineering");
        courseReq.setCode("SE101");
        courseReq.setSemester("Spring");
        courseReq.setAcademicYear("2025-2026");
        courseReq.setFaculty("Computer Science");
        courseReq.setLecturerIds(java.util.List.of(GV_UID));
        courseReq.setEnrolledClasses(java.util.List.of("K63"));
        courseReq.setEnrolledMssv(java.util.List.of("2101000001", "2101000002", "2101000003"));

        MvcResult courseResult = mockMvc.perform(post("/api/v1/courses")
                .header("Authorization", "Bearer token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(courseReq)))
                .andExpect(status().isCreated())
                .andReturn();

        courseId = UUID.fromString(objectMapper.readTree(courseResult.getResponse().getContentAsString())
                .get("data").get("id").asText());

        // GV creates topic with slot=1
        mockUid(GV_UID, "gv@test.com");
        var topicReq = new com.doan.backend.modules.topic.dto.request.CreateTopicRequest();
        topicReq.setTitle("Mobile App Development");
        topicReq.setDescription("Build a Flutter mobile app");
        topicReq.setDifficulty(com.doan.backend.modules.topic.entity.TopicDifficulty.HARD);
        topicReq.setMaxGroups(1);
        topicReq.setTechnologies(java.util.List.of("Flutter", "Firebase"));

        MvcResult topicResult = mockMvc.perform(post("/api/v1/courses/" + courseId + "/topics")
                .header("Authorization", "Bearer token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(topicReq)))
                .andExpect(status().isCreated())
                .andReturn();

        topicId = UUID.fromString(objectMapper.readTree(topicResult.getResponse().getContentAsString())
                .get("data").get("id").asText());

        // SV1 creates group
        mockUid(SV1_UID, "sv1@test.com");
        String groupId = createGroup(SV1_UID, courseId, "Team Alpha");

        // Get invite code for SV2 to join
        MvcResult groupResult = mockMvc.perform(get("/api/v1/groups/" + groupId)
                .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andReturn();

        String inviteCode = objectMapper.readTree(groupResult.getResponse().getContentAsString())
                .get("data").get("inviteCode").asText();

        // SV2 joins group
        mockUid(SV2_UID, "sv2@test.com");
        joinGroup(SV2_UID, inviteCode);

        // SV1 submits registration
        mockUid(SV1_UID, "sv1@test.com");
        submitRegistration(SV1_UID, UUID.fromString(groupId), topicId);

        // Get registration id
        MvcResult regListResult = mockMvc.perform(get("/api/v1/groups/" + groupId + "/registrations")
                .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andReturn();

        UUID regId = UUID.fromString(objectMapper.readTree(regListResult.getResponse().getContentAsString())
                .get("data").get(0).get("id").asText());
        String regStatus = objectMapper.readTree(regListResult.getResponse().getContentAsString())
                .get("data").get(0).get("status").asText();
        assertThat(regStatus).isEqualTo("approved");
        assertThat(regId).isNotNull();

        // Verify group status is REGISTERED
        mockUid(SV1_UID, "sv1@test.com");
        MvcResult finalGroupResult = mockMvc.perform(get("/api/v1/groups/" + groupId)
                .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andReturn();

        String groupStatus = objectMapper.readTree(finalGroupResult.getResponse().getContentAsString())
                .get("data").get("status").asText();
        assertThat(groupStatus).isEqualTo("registered");
    }

    @Test
    void register_topic_race_condition_second_fails() throws Exception {
        // Same setup: admin creates course, lecturer creates topic with slot=1.
        mockUid(ADMIN_UID, "admin@test.com");

        var courseReq = new com.doan.backend.modules.course.dto.request.CreateCourseRequest();
        courseReq.setName("Distributed Systems");
        courseReq.setCode("DS202");
        courseReq.setSemester("Spring");
        courseReq.setAcademicYear("2025-2026");
        courseReq.setFaculty("Computer Science");
        courseReq.setLecturerIds(java.util.List.of(GV_UID));
        courseReq.setEnrolledClasses(java.util.List.of("K63"));
        courseReq.setEnrolledMssv(java.util.List.of("2101000001", "2101000002", "2101000003"));

        MvcResult courseResult = mockMvc.perform(post("/api/v1/courses")
                .header("Authorization", "Bearer token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(courseReq)))
                .andExpect(status().isCreated())
                .andReturn();

        UUID raceCourseId = UUID.fromString(objectMapper.readTree(courseResult.getResponse().getContentAsString())
                .get("data").get("id").asText());

        mockUid(GV_UID, "gv@test.com");
        var topicReq = new com.doan.backend.modules.topic.dto.request.CreateTopicRequest();
        topicReq.setTitle("Microservices Project");
        topicReq.setDescription("Build microservices");
        topicReq.setDifficulty(com.doan.backend.modules.topic.entity.TopicDifficulty.MEDIUM);
        topicReq.setMaxGroups(1);
        topicReq.setTechnologies(java.util.List.of("Spring Boot", "Docker"));

        MvcResult topicResult = mockMvc.perform(post("/api/v1/courses/" + raceCourseId + "/topics")
                .header("Authorization", "Bearer token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(topicReq)))
                .andExpect(status().isCreated())
                .andReturn();

        UUID raceTopicId = UUID.fromString(objectMapper.readTree(topicResult.getResponse().getContentAsString())
                .get("data").get("id").asText());

        // SV1 creates group A
        mockUid(SV1_UID, "sv1@test.com");
        String groupAId = createGroup(SV1_UID, raceCourseId, "Group A");

        // SV3 creates group B
        mockUid(SV3_UID, "sv3@test.com");
        String groupBId = createGroup(SV3_UID, raceCourseId, "Group B");

        // First group reserves the only slot immediately.
        mockUid(SV1_UID, "sv1@test.com");
        submitRegistration(SV1_UID, UUID.fromString(groupAId), raceTopicId);

        // Second group should get conflict because topic slot was already reserved.
        mockUid(SV3_UID, "sv3@test.com");
        mockMvc.perform(post("/api/v1/registrations")
                .header("Authorization", "Bearer token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new CreateRegistrationRequest(
                        UUID.fromString(groupBId), raceTopicId))))
                .andExpect(status().isConflict());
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
}
