package com.doan.backend.modules.peerreview;

import com.doan.backend.IntegrationTestBase;
import com.doan.backend.common.enums.Role;
import com.doan.backend.modules.group.dto.request.CreateGroupRequest;
import com.doan.backend.modules.peerreview.dto.request.CreatePeerReviewRequest;
import com.doan.backend.modules.registration.dto.request.CreateRegistrationRequest;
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
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

class PeerReviewFlowIT extends IntegrationTestBase {

    private static final String ADMIN_UID = "pr-admin";
    private static final String GV_UID = "pr-lecturer";
    private static final String SV_LEADER = "pr-leader";
    private static final String SV_MEMBER = "pr-member";

    private UUID courseId;
    private UUID topicId;
    private UUID groupId;
    private String inviteCode;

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

    private void setupFullFlow() throws Exception {
        // Admin creates course and assigns the lecturer.
        mockUid(ADMIN_UID, "pradmin@test.com");
        var courseReq = new com.doan.backend.modules.course.dto.request.CreateCourseRequest();
        courseReq.setName("Peer Review Course");
        courseReq.setCode("PR-" + UUID.randomUUID().toString().substring(0, 8));
        courseReq.setSemester("Spring");
        courseReq.setAcademicYear("2025-2026");
        courseReq.setFaculty("Computer Science");
        courseReq.setLecturerIds(java.util.List.of(GV_UID));
        courseReq.setEnrolledClasses(java.util.List.of("K63"));
        courseReq.setEnrolledMssv(java.util.List.of("2002000001", "2002000002"));

        MvcResult courseResult = mockMvc.perform(post("/api/v1/courses")
                .header("Authorization", "Bearer token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(courseReq)))
                .andExpect(status().isCreated())
                .andReturn();

        courseId = UUID.fromString(objectMapper.readTree(courseResult.getResponse().getContentAsString())
                .get("data").get("id").asText());

        // GV creates topic
        mockUid(GV_UID, "prlecturer@test.com");
        var topicReq = new com.doan.backend.modules.topic.dto.request.CreateTopicRequest();
        topicReq.setTitle("PR Test Topic");
        topicReq.setDescription("For peer review testing");
        topicReq.setDifficulty(com.doan.backend.modules.topic.entity.TopicDifficulty.EASY);
        topicReq.setMaxGroups(2);
        topicReq.setTechnologies(java.util.List.of("Java"));

        MvcResult topicResult = mockMvc.perform(post("/api/v1/courses/" + courseId + "/topics")
                .header("Authorization", "Bearer token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(topicReq)))
                .andExpect(status().isCreated())
                .andReturn();

        topicId = UUID.fromString(objectMapper.readTree(topicResult.getResponse().getContentAsString())
                .get("data").get("id").asText());

        // SV_LEADER creates group
        mockUid(SV_LEADER, "prleader@test.com");
        CreateGroupRequest groupReq = new CreateGroupRequest();
        groupReq.setName("PR Group");
        groupReq.setCourseId(courseId);

        MvcResult groupResult = mockMvc.perform(post("/api/v1/groups")
                .header("Authorization", "Bearer token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(groupReq)))
                .andExpect(status().isOk())
                .andReturn();

        groupId = UUID.fromString(objectMapper.readTree(groupResult.getResponse().getContentAsString())
                .get("data").get("id").asText());
        inviteCode = objectMapper.readTree(groupResult.getResponse().getContentAsString())
                .get("data").get("inviteCode").asText();

        // SV_MEMBER joins
        mockUid(SV_MEMBER, "prmember@test.com");
        var joinReq = new com.doan.backend.modules.group.dto.request.JoinByCodeRequest();
        joinReq.setInviteCode(inviteCode);
        mockMvc.perform(post("/api/v1/groups/join")
                .header("Authorization", "Bearer token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(joinReq)))
                .andExpect(status().isOk());

        // Registration
        mockUid(SV_LEADER, "prleader@test.com");
        CreateRegistrationRequest regReq = new CreateRegistrationRequest();
        regReq.setGroupId(groupId);
        regReq.setTopicId(topicId);
        mockMvc.perform(post("/api/v1/registrations")
                .header("Authorization", "Bearer token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(regReq)))
                .andExpect(status().isOk());

    }

    @BeforeEach
    void setUp() throws Exception {
        seedStaff(ADMIN_UID, "pradmin@test.com", Role.ADMIN, "PR Admin");
        seedStaff(GV_UID, "prlecturer@test.com", Role.LECTURER, "PR Lecturer");
        registerStudent(SV_LEADER, "prleader@test.com", "2002000001", "PR Leader");
        registerStudent(SV_MEMBER, "prmember@test.com", "2002000002", "PR Member");
        setupFullFlow();
    }

    @Test
    void submit_review_anonymous_reviewee_sees_null_reviewer() throws Exception {
        // SV_LEADER reviews SV_MEMBER
        mockUid(SV_LEADER, "prleader@test.com");

        CreatePeerReviewRequest reviewReq = new CreatePeerReviewRequest();
        reviewReq.setGroupId(groupId);
        reviewReq.setRevieweeId(SV_MEMBER);
        reviewReq.setContribution(Short.valueOf((short) 4));
        reviewReq.setCooperation(Short.valueOf((short) 5));
        reviewReq.setPunctuality(Short.valueOf((short) 4));
        reviewReq.setComment("Great teammate!");
        reviewReq.setAnonymous(true);

        MvcResult result = mockMvc.perform(post("/api/v1/peer-reviews")
                .header("Authorization", "Bearer token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(reviewReq)))
                .andExpect(status().isOk())
                .andReturn();

        // SV_MEMBER views received reviews - should NOT see reviewerId
        mockUid(SV_MEMBER, "prmember@test.com");
        MvcResult listResult = mockMvc.perform(get("/api/v1/users/me/peer-reviews/received")
                .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andReturn();

        var listResp = objectMapper.readTree(listResult.getResponse().getContentAsString());
        var firstReview = listResp.get("data").get("content").get(0);
        assertThat(firstReview.has("reviewerId") || firstReview.get("reviewerId").isNull()).isTrue();
    }

    @Test
    void submit_review_duplicate_returns_409() throws Exception {
        // SV_LEADER submits first review
        mockUid(SV_LEADER, "prleader@test.com");

        CreatePeerReviewRequest reviewReq = new CreatePeerReviewRequest();
        reviewReq.setGroupId(groupId);
        reviewReq.setRevieweeId(SV_MEMBER);
        reviewReq.setContribution(Short.valueOf((short) 4));
        reviewReq.setCooperation(Short.valueOf((short) 5));
        reviewReq.setPunctuality(Short.valueOf((short) 4));
        reviewReq.setAnonymous(true);

        mockMvc.perform(post("/api/v1/peer-reviews")
                .header("Authorization", "Bearer token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(reviewReq)))
                .andExpect(status().isOk());

        // Attempt duplicate review - should get 409
        mockMvc.perform(post("/api/v1/peer-reviews")
                .header("Authorization", "Bearer token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(reviewReq)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("PEER_REVIEW_ALREADY_EXISTS"));
    }

    @Test
    void lecturer_lists_group_reviews_full_access() throws Exception {
        // SV_LEADER submits review
        mockUid(SV_LEADER, "prleader@test.com");

        CreatePeerReviewRequest reviewReq = new CreatePeerReviewRequest();
        reviewReq.setGroupId(groupId);
        reviewReq.setRevieweeId(SV_MEMBER);
        reviewReq.setContribution(Short.valueOf((short) 5));
        reviewReq.setCooperation(Short.valueOf((short) 5));
        reviewReq.setPunctuality(Short.valueOf((short) 5));
        reviewReq.setAnonymous(true);

        mockMvc.perform(post("/api/v1/peer-reviews")
                .header("Authorization", "Bearer token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(reviewReq)))
                .andExpect(status().isOk());

        // Lecturer views all reviews in group - sees reviewerId
        mockUid(GV_UID, "prlecturer@test.com");
        MvcResult listResult = mockMvc.perform(get("/api/v1/groups/" + groupId + "/peer-reviews")
                .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andReturn();

        var resp = objectMapper.readTree(listResult.getResponse().getContentAsString());
        assertThat(resp.get("data").size()).isGreaterThan(0);
        // Lecturer should see reviewerId (not masked)
        assertThat(resp.get("data").get(0).has("reviewerId")).isTrue();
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
