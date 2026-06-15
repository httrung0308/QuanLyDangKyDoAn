package com.doan.backend.modules.group;

import com.doan.backend.IntegrationTestBase;
import com.doan.backend.common.enums.Role;
import com.doan.backend.modules.course.dto.request.CreateCourseRequest;
import com.doan.backend.modules.group.dto.request.CreateGroupRequest;
import com.doan.backend.modules.group.dto.request.JoinByCodeRequest;
import com.doan.backend.modules.group.dto.request.UpdateGroupRequest;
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
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class GroupManagementRestIT extends IntegrationTestBase {
    private static final String ADMIN_UID = "phase2-admin", LECTURER_UID = "phase2-lecturer", LEADER_UID = "phase2-leader";
    private static final String MEMBER_UID = "phase2-member", OUTSIDER_UID = "phase2-outsider";
    @Autowired
    private UserRepository userRepository;

    private UUID courseId;
    private String groupId;
    private String inviteCode;

    @BeforeEach
    void seedData() throws Exception {
        seedStaff(ADMIN_UID, "phase2-admin@test.com", Role.ADMIN, "System Admin");
        seedLecturer();
        registerStudent(LEADER_UID, "phase2-leader@test.com", "2605230001", "Leader One");
        registerStudent(MEMBER_UID, "phase2-member@test.com", "2605230002", "Member Two");
        registerStudent(OUTSIDER_UID, "phase2-outsider@test.com", "2605230003", "Outsider Three");
        courseId = createCourse();
        groupId = createGroup(LEADER_UID, "Phase 2 Team");
        inviteCode = getInviteCode(LEADER_UID, groupId);
        joinGroup(MEMBER_UID, inviteCode);
    }

    @Test
    void leader_can_rename_group_and_member_cannot() throws Exception {
        UpdateGroupRequest request = UpdateGroupRequest.builder().name("Renamed Team").build();

        mockUid(LEADER_UID, "phase2-leader@test.com");
        mockMvc.perform(patch("/api/v1/groups/" + groupId)
                        .header("Authorization", "Bearer token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.name").value("Renamed Team"));

        request.setName("Member Rename");
        mockUid(MEMBER_UID, "phase2-member@test.com");
        mockMvc.perform(patch("/api/v1/groups/" + groupId)
                        .header("Authorization", "Bearer token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isForbidden());
    }

    @Test
    void enrolled_student_can_list_course_groups_and_preview_invite_without_joining() throws Exception {
        mockUid(OUTSIDER_UID, "phase2-outsider@test.com");

        mockMvc.perform(get("/api/v1/courses/" + courseId + "/groups")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[0].id").value(groupId));

        mockMvc.perform(get("/api/v1/groups/invite/" + inviteCode + "/preview")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.id").value(groupId));

        CreateGroupRequest request = new CreateGroupRequest();
        request.setName("Outsider Still Free To Create");
        request.setCourseId(courseId);
        mockMvc.perform(post("/api/v1/groups")
                        .header("Authorization", "Bearer token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk());
    }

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

    private void seedLecturer() {
        seedStaff(LECTURER_UID, "phase2-lecturer@test.com", Role.LECTURER, "Phase Two Lecturer");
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

    private void registerStudent(String uid, String email, String mssv, String name) throws Exception {
        if (userRepository.existsById(uid)) return;
        mockUid(uid, email);
        RegisterUserRequest request = new RegisterUserRequest();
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

    private UUID createCourse() throws Exception {
        mockUid(ADMIN_UID, "phase2-admin@test.com");
        CreateCourseRequest request = new CreateCourseRequest();
        request.setName("Phase 2 Course");
        request.setCode("P2-" + UUID.randomUUID().toString().substring(0, 8));
        request.setSemester("Spring");
        request.setAcademicYear("2025-2026");
        request.setFaculty("Computer Science");
        request.setLecturerIds(List.of(LECTURER_UID));
        request.setEnrolledClasses(List.of("K63"));
        request.setEnrolledMssv(List.of("2605230001", "2605230002", "2605230003"));

        MvcResult result = mockMvc.perform(post("/api/v1/courses")
                        .header("Authorization", "Bearer token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated())
                .andReturn();

        return UUID.fromString(objectMapper.readTree(result.getResponse().getContentAsString())
                .get("data").get("id").asText());
    }

    private String createGroup(String uid, String name) throws Exception {
        mockUid(uid, uid + "@test.com");
        CreateGroupRequest request = new CreateGroupRequest();
        request.setName(name);
        request.setCourseId(courseId);

        MvcResult result = mockMvc.perform(post("/api/v1/groups")
                        .header("Authorization", "Bearer token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andReturn();

        return objectMapper.readTree(result.getResponse().getContentAsString())
                .get("data").get("id").asText();
    }

    private String getInviteCode(String uid, String id) throws Exception {
        mockUid(uid, uid + "@test.com");
        MvcResult result = mockMvc.perform(get("/api/v1/groups/" + id)
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andReturn();
        return objectMapper.readTree(result.getResponse().getContentAsString())
                .get("data").get("inviteCode").asText();
    }

    private void joinGroup(String uid, String code) throws Exception {
        mockUid(uid, uid + "@test.com");
        JoinByCodeRequest request = new JoinByCodeRequest();
        request.setInviteCode(code);

        mockMvc.perform(post("/api/v1/groups/join")
                        .header("Authorization", "Bearer token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk());
    }
}
