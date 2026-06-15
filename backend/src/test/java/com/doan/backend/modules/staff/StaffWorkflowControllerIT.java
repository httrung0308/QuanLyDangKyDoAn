package com.doan.backend.modules.staff;

import com.doan.backend.IntegrationTestBase;
import com.doan.backend.common.enums.Role;
import com.doan.backend.modules.course.dto.request.CreateCourseRequest;
import com.doan.backend.modules.course.entity.CourseEntity;
import com.doan.backend.modules.course.entity.CourseStatus;
import com.doan.backend.modules.course.repository.CourseRepository;
import com.doan.backend.modules.group.dto.request.CreateGroupRequest;
import com.doan.backend.modules.registration.dto.request.CreateRegistrationRequest;
import com.doan.backend.modules.topic.dto.request.CreateTopicRequest;
import com.doan.backend.modules.topic.entity.TopicDifficulty;
import com.doan.backend.modules.user.dto.request.RegisterUserRequest;
import com.doan.backend.modules.user.entity.UserEntity;
import com.doan.backend.modules.user.repository.UserRepository;
import com.google.firebase.auth.FirebaseToken;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MvcResult;

import java.time.LocalDate;
import java.util.List;
import java.util.Set;
import java.util.UUID;

import static org.hamcrest.Matchers.containsString;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class StaffWorkflowControllerIT extends IntegrationTestBase {

    private static final String ADMIN_UID = "staff-admin";
    private static final String LECTURER_UID = "staff-lecturer";
    private static final String OTHER_LECTURER_UID = "staff-other-lecturer";
    private static final String STUDENT_UID = "staff-student";
    private static final String STUDENT_TWO_UID = "staff-student-two";
    private static final String STUDENT_THREE_UID = "staff-student-three";

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private CourseRepository courseRepository;

    private UUID courseId;
    private UUID groupId;
    private String academicYear;

    @BeforeEach
    void setUp() throws Exception {
        seedStaff(ADMIN_UID, Role.ADMIN);
        seedStaff(LECTURER_UID, Role.LECTURER);
        seedStaff(OTHER_LECTURER_UID, Role.LECTURER);
        registerStudent(STUDENT_UID, "2605251001", "Staff Student");
        registerStudent(STUDENT_TWO_UID, "2605251002", "Staff Student Two");
        registerStudent(STUDENT_THREE_UID, "2605251003", "Staff Student Three");
        seedWorkflow();
    }

    @Test
    void admin_canReadAnyCourseWorkflow() throws Exception {
        mockToken(ADMIN_UID);

        mockMvc.perform(get("/api/v1/staff/courses/" + courseId + "/workflow")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.courseId").value(courseId.toString()))
                .andExpect(jsonPath("$.data.totalTopics").value(1))
                .andExpect(jsonPath("$.data.registeredGroups").value(1));
    }

    @Test
    void dashboardSummary_returnsRoleScopedAggregates() throws Exception {
        seedArchivedLecturerCourse();
        mockToken(LECTURER_UID);

        mockMvc.perform(get("/api/v1/staff/dashboard/summary")
                        .param("semester", "Spring")
                        .param("academicYear", academicYear)
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.activeCourses").value(1))
                .andExpect(jsonPath("$.data.totalTopics").value(1))
                .andExpect(jsonPath("$.data.registeredGroups").value(1))
                .andExpect(jsonPath("$.data.topicStatusCounts[0].key").value("approved"));
    }

    @Test
    void dashboardCourses_matchesActiveRoleScopedSummaryFilters() throws Exception {
        seedArchivedLecturerCourse();
        mockToken(LECTURER_UID);

        mockMvc.perform(get("/api/v1/staff/dashboard/courses")
                        .param("semester", "Spring")
                        .param("academicYear", academicYear)
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.totalElements").value(1))
                .andExpect(jsonPath("$.data.items[0].courseId").value(courseId.toString()))
                .andExpect(jsonPath("$.data.items[0].courseName").value("Staff Workflow"))
                .andExpect(jsonPath("$.data.items[0].totalTopics").value(1))
                .andExpect(jsonPath("$.data.items[0].registeredGroups").value(1));

        mockToken(OTHER_LECTURER_UID);
        mockMvc.perform(get("/api/v1/staff/dashboard/courses")
                        .param("semester", "Spring")
                        .param("academicYear", academicYear)
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.totalElements").value(0));
    }

    @Test
    void lecturer_canReadOnlyOwnedCourseWorkflow() throws Exception {
        mockToken(LECTURER_UID);
        mockMvc.perform(get("/api/v1/staff/courses/" + courseId + "/workflow")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk());

        mockToken(OTHER_LECTURER_UID);
        mockMvc.perform(get("/api/v1/staff/courses/" + courseId + "/workflow")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value("COURSE_NOT_LECTURER"));
    }

    @Test
    void staff_canListMinimalGroupsWithoutMembership() throws Exception {
        mockToken(LECTURER_UID);

        mockMvc.perform(get("/api/v1/staff/courses/" + courseId + "/groups")
                        .param("size", "200")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.size").value(100))
                .andExpect(jsonPath("$.data.items[0].name").value("Staff Audit Team"))
                .andExpect(jsonPath("$.data.items[0].memberCount").value(2))
                .andExpect(jsonPath("$.data.items[0].members").doesNotExist());
    }

    @Test
    void staff_canInspectGroupHistoryAndPagedUngroupedRosterWithoutStudentDocumentData() throws Exception {
        mockToken(LECTURER_UID);

        mockMvc.perform(get("/api/v1/staff/courses/" + courseId + "/groups/" + groupId)
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.members.length()").value(2))
                .andExpect(jsonPath("$.data.registrationHistory[0].topicTitle").value("=Spreadsheet Risk"))
                .andExpect(jsonPath("$.data.inviteCode").doesNotExist())
                .andExpect(jsonPath("$.data.documents").doesNotExist());

        mockMvc.perform(get("/api/v1/staff/courses/" + courseId + "/ungrouped-students")
                        .param("page", "0")
                        .param("size", "1")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.totalElements").value(1))
                .andExpect(jsonPath("$.data.items[0].mssv").value("2605251003"))
                .andExpect(jsonPath("$.data.items[0].displayName").value("Staff Student Three"));
    }

    @Test
    void nonOwningLecturer_cannotInspectGroupOrUngroupedRoster() throws Exception {
        mockToken(OTHER_LECTURER_UID);

        mockMvc.perform(get("/api/v1/staff/courses/" + courseId + "/groups/" + groupId)
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value("COURSE_NOT_LECTURER"));

        mockMvc.perform(get("/api/v1/staff/courses/" + courseId + "/ungrouped-students")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value("COURSE_NOT_LECTURER"));
    }

    @Test
    void topicsExport_returnsSafeDownloadHeaders() throws Exception {
        mockToken(ADMIN_UID);

        MvcResult result = mockMvc.perform(get("/api/v1/staff/courses/" + courseId + "/exports/topics")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andExpect(header().string("Content-Type", containsString(
                        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")))
                .andExpect(header().string("Content-Disposition", containsString("attachment")))
                .andExpect(header().string("Content-Disposition", containsString("topics-SW-")))
                .andReturn();

        try (var workbook = new XSSFWorkbook(new java.io.ByteArrayInputStream(
                result.getResponse().getContentAsByteArray()))) {
            var titleCell = workbook.getSheetAt(0).getRow(1).getCell(1);
            org.assertj.core.api.Assertions.assertThat(titleCell.getStringCellValue()).isEqualTo("'=Spreadsheet Risk");
        }
    }

    @Test
    void rosterExport_marksNonLeaderMembersAsGrouped() throws Exception {
        mockToken(ADMIN_UID);

        MvcResult result = mockMvc.perform(get("/api/v1/staff/courses/" + courseId + "/exports/roster")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isOk())
                .andReturn();

        try (var workbook = new XSSFWorkbook(new java.io.ByteArrayInputStream(
                result.getResponse().getContentAsByteArray()))) {
            var sheet = workbook.getSheetAt(0);
            org.assertj.core.api.Assertions.assertThat(sheet.getRow(1).getCell(2).getStringCellValue()).isEqualTo("grouped");
            org.assertj.core.api.Assertions.assertThat(sheet.getRow(2).getCell(2).getStringCellValue()).isEqualTo("grouped");
        }
    }

    @Test
    void student_cannotReadStaffEndpoints() throws Exception {
        mockToken(STUDENT_UID);

        mockMvc.perform(get("/api/v1/staff/courses/" + courseId + "/workflow")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value("ACCESS_DENIED"));
    }

    private void seedWorkflow() throws Exception {
        mockToken(ADMIN_UID);
        academicYear = "AY-" + UUID.randomUUID().toString().substring(0, 8);
        CreateCourseRequest course = CreateCourseRequest.builder()
                .name("Staff Workflow")
                .code("SW-\"" + UUID.randomUUID().toString().substring(0, 8))
                .semester("Spring")
                .academicYear(academicYear)
                .faculty("Computer Science")
                .lecturerIds(List.of(LECTURER_UID))
                .enrolledMssv(List.of("2605251001", "2605251002", "2605251003"))
                .build();
        MvcResult courseResult = mockMvc.perform(post("/api/v1/courses")
                        .header("Authorization", "Bearer token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(course)))
                .andExpect(status().isCreated())
                .andReturn();
        courseId = UUID.fromString(objectMapper.readTree(courseResult.getResponse().getContentAsString())
                .get("data").get("id").asText());

        mockToken(LECTURER_UID);
        MvcResult topicResult = mockMvc.perform(post("/api/v1/courses/" + courseId + "/topics")
                        .header("Authorization", "Bearer token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(CreateTopicRequest.builder()
                                .title("=Spreadsheet Risk")
                                .description("Export must be text-safe.")
                                .difficulty(TopicDifficulty.MEDIUM)
                                .maxGroups(3)
                                .technologies(List.of("Spring"))
                                .build())))
                .andExpect(status().isCreated())
                .andReturn();
        UUID topicId = UUID.fromString(objectMapper.readTree(topicResult.getResponse().getContentAsString())
                .get("data").get("id").asText());

        mockToken(STUDENT_UID);
        MvcResult groupResult = mockMvc.perform(post("/api/v1/groups")
                        .header("Authorization", "Bearer token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(CreateGroupRequest.builder()
                                .name("Staff Audit Team")
                                .courseId(courseId)
                                .build())))
                .andExpect(status().isOk())
                .andReturn();
        groupId = UUID.fromString(objectMapper.readTree(groupResult.getResponse().getContentAsString())
                .get("data").get("id").asText());
        String inviteCode = objectMapper.readTree(groupResult.getResponse().getContentAsString())
                .get("data").get("inviteCode").asText();

        mockToken(STUDENT_TWO_UID);
        mockMvc.perform(post("/api/v1/groups/join")
                        .header("Authorization", "Bearer token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"inviteCode\":\"" + inviteCode + "\"}"))
                .andExpect(status().isOk());

        mockToken(STUDENT_UID);
        mockMvc.perform(post("/api/v1/registrations")
                        .header("Authorization", "Bearer token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(CreateRegistrationRequest.builder()
                                .groupId(groupId)
                                .topicId(topicId)
                                .build())))
                .andExpect(status().isOk());
    }

    private void registerStudent(String uid, String mssv, String name) throws Exception {
        if (userRepository.existsById(uid)) return;
        mockToken(uid);
        RegisterUserRequest request = RegisterUserRequest.builder()
                .mssv(mssv)
                .displayName(name)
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

    private void seedStaff(String uid, Role role) {
        if (userRepository.existsById(uid)) return;
        userRepository.save(UserEntity.builder()
                .id(uid)
                .email(uid + "@test.com")
                .displayName(uid)
                .role(role)
                .faculty("Computer Science")
                .isActive(true)
                .mustChangePassword(false)
                .build());
    }

    private void seedArchivedLecturerCourse() {
        courseRepository.save(CourseEntity.builder()
                .id(UUID.randomUUID())
                .name("Archived Staff Workflow")
                .code("ARCH-" + UUID.randomUUID().toString().substring(0, 8))
                .semester("Spring")
                .academicYear(academicYear)
                .faculty("Computer Science")
                .minGroupSize(1)
                .maxGroupSize(5)
                .allowCustomTopic(false)
                .enrolledMssv(List.of())
                .lecturerIds(Set.of(LECTURER_UID))
                .status(CourseStatus.ARCHIVED)
                .build());
    }

    private void mockToken(String uid) {
        try {
            FirebaseToken token = Mockito.mock(FirebaseToken.class);
            when(token.getUid()).thenReturn(uid);
            when(token.getEmail()).thenReturn(uid + "@test.com");
            when(firebaseAuth.verifyIdToken(anyString())).thenReturn(token);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }
}
