package com.doan.backend.modules.admin;

import com.doan.backend.modules.admin.dto.request.CreateLecturerRequest;
import com.doan.backend.modules.admin.dto.response.CreateLecturerResponse;
import com.doan.backend.modules.admin.dto.response.DashboardStatsResponse;
import com.doan.backend.modules.admin.dto.response.StudentListUploadResponse;
import com.doan.backend.modules.admin.service.impl.AdminLecturerServiceImpl;
import com.doan.backend.modules.admin.service.impl.AdminStatsServiceImpl;
import com.doan.backend.modules.admin.service.impl.AdminStudentListServiceImpl;
import com.doan.backend.modules.admin.service.impl.FirebaseStatusSyncReconciliationService;
import com.doan.backend.modules.admin.service.impl.FirebaseStatusSyncQueueService;
import com.doan.backend.modules.admin.entity.FirebaseStatusSyncEntity;
import com.doan.backend.modules.admin.repository.FirebaseStatusSyncRepository;
import com.doan.backend.modules.course.entity.CourseEntity;
import com.doan.backend.modules.user.entity.UserEntity;
import com.doan.backend.modules.user.repository.UserRepository;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.modules.group.repository.GroupMemberRepository;
import com.doan.backend.modules.user.service.UserService;
import com.doan.backend.modules.course.repository.CourseRepository;
import com.doan.backend.modules.topic.repository.TopicRepository;
import com.doan.backend.modules.registration.repository.RegistrationRepository;
import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseAuthException;
import com.google.firebase.auth.UserRecord;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.io.ByteArrayOutputStream;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class AdminServiceTest {

    @Mock
    private FirebaseAuth firebaseAuth;
    @Mock
    private UserRepository userRepository;
    @Mock
    private GroupRepository groupRepository;
    @Mock
    private GroupMemberRepository groupMemberRepository;
    @Mock
    private UserService userService;
    @Mock
    private CourseRepository courseRepository;
    @Mock
    private FirebaseStatusSyncRepository firebaseStatusSyncRepository;
    @Mock
    private FirebaseStatusSyncQueueService firebaseStatusSyncQueueService;
    @Mock
    private TopicRepository topicRepository;
    @Mock
    private RegistrationRepository registrationRepository;

    @InjectMocks
    private AdminLecturerServiceImpl adminLecturerService;
    @InjectMocks
    private AdminStatsServiceImpl adminStatsService;

    @Test
    void createLecturer_success() throws FirebaseAuthException {
        CreateLecturerRequest request = new CreateLecturerRequest();
        request.setEmail("newlecturer@test.com");
        request.setFullName("New Lecturer");
        request.setFaculty("Computer Science");
        request.setPhone("0912345678");

        String newUid = "new-lecturer-uid";
        UserRecord fbUser = mock(UserRecord.class);

        when(firebaseAuth.createUser(any(UserRecord.CreateRequest.class))).thenReturn(fbUser);
        when(fbUser.getUid()).thenReturn(newUid);
        when(userRepository.save(any(UserEntity.class))).thenAnswer(inv -> inv.getArgument(0));
        when(userRepository.existsByEmail(anyString())).thenReturn(false);

        CreateLecturerResponse response = adminLecturerService.createLecturer(request);

        assertThat(response.getUid()).isEqualTo(newUid);
        assertThat(response.getEmail()).isEqualTo("newlecturer@test.com");
        assertThat(response.getTempPassword()).isNotBlank();
        verify(firebaseAuth).createUser(any(UserRecord.CreateRequest.class));
        verify(userRepository).save(argThat(e -> "0912345678".equals(e.getPhone())));
    }

    @Test
    void createLecturer_emailAlreadyExists_throws() {
        CreateLecturerRequest request = new CreateLecturerRequest();
        request.setEmail("existing@test.com");
        request.setFullName("Lecturer");
        request.setFaculty("CS");

        when(userRepository.existsByEmail(anyString())).thenReturn(true);

        assertThatThrownBy(() -> adminLecturerService.createLecturer(request))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.LECTURER_EMAIL_EXISTS));
    }

    @Test
    void getDashboardStats_returnsCorrectStats() {
        when(userRepository.countByRole(Role.STUDENT)).thenReturn(105L);
        when(userRepository.countByRole(Role.LECTURER)).thenReturn(12L);
        when(courseRepository.countActive()).thenReturn(10L);
        when(topicRepository.countTotal()).thenReturn(50L);
        when(registrationRepository.countPending()).thenReturn(8L);
        when(groupRepository.count()).thenReturn(30L);
        when(groupRepository.countByStatus("registered")).thenReturn(25L);

        DashboardStatsResponse stats = adminStatsService.getDashboardStats();

        assertThat(stats.getStudents()).isEqualTo(105L);
        assertThat(stats.getLecturers()).isEqualTo(12L);
        assertThat(stats.getActiveCourses()).isEqualTo(10L);
        assertThat(stats.getTotalGroups()).isEqualTo(30L);
        assertThat(stats.getRegisteredGroups()).isEqualTo(25L);
    }

    @Test
    void disableUser_setsInactiveAndDisablesFirebase() throws FirebaseAuthException {
        String userUid = "user-to-disable";

        when(userRepository.findByIdForUpdate(userUid)).thenReturn(Optional.of(
                UserEntity.builder().id(userUid).isActive(true).role(Role.STUDENT).build()));
        when(userRepository.save(any(UserEntity.class))).thenAnswer(inv -> inv.getArgument(0));
        when(firebaseAuth.updateUser(any(UserRecord.UpdateRequest.class))).thenReturn(mock(UserRecord.class));
        when(groupRepository.findByLeaderId(userUid)).thenReturn(List.of());

        AdminStudentListServiceImpl adminStudentListService =
                new AdminStudentListServiceImpl(userRepository, courseRepository, groupRepository, groupMemberRepository, userService, firebaseAuth, firebaseStatusSyncQueueService);
        adminStudentListService.disableUser(userUid);

        verify(userRepository).save(argThat(e -> !e.getIsActive()));
    }

    @Test
    void enableUser_setsActiveAndEnablesFirebase() throws FirebaseAuthException {
        String userUid = "user-to-enable";

        when(userRepository.findByIdForUpdate(userUid)).thenReturn(Optional.of(
                UserEntity.builder().id(userUid).isActive(false).role(Role.STUDENT).build()));
        when(firebaseAuth.updateUser(any(UserRecord.UpdateRequest.class))).thenReturn(mock(UserRecord.class));
        when(userService.setActive(userUid, true)).thenReturn(null);

        AdminStudentListServiceImpl adminStudentListService =
                new AdminStudentListServiceImpl(userRepository, courseRepository, groupRepository, groupMemberRepository, userService, firebaseAuth, firebaseStatusSyncQueueService);
        adminStudentListService.enableUser(userUid);

        verify(userService).setActive(userUid, true);
    }

    @Test
    void disableUser_rollsBackFirebaseStatusWhenDatabaseTransactionRollsBack() throws FirebaseAuthException {
        String uid = "failed-disable";
        when(userRepository.findByIdForUpdate(uid)).thenReturn(Optional.of(
                UserEntity.builder().id(uid).isActive(true).role(Role.LECTURER).build()));
        when(firebaseAuth.updateUser(any(UserRecord.UpdateRequest.class))).thenReturn(mock(UserRecord.class));
        TransactionSynchronizationManager.initSynchronization();
        try {
            AdminStudentListServiceImpl service =
                    new AdminStudentListServiceImpl(userRepository, courseRepository, groupRepository, groupMemberRepository, userService, firebaseAuth, firebaseStatusSyncQueueService);
            service.disableUser(uid);
            TransactionSynchronizationManager.getSynchronizations().forEach(
                    sync -> sync.afterCompletion(TransactionSynchronization.STATUS_ROLLED_BACK));
        } finally {
            TransactionSynchronizationManager.clearSynchronization();
        }

        verify(firebaseAuth).updateUser(any(UserRecord.UpdateRequest.class));
        verify(firebaseStatusSyncQueueService).enqueue(eq(uid), eq(false), anyString());
    }

    @Test
    void enableUser_rollsBackFirebaseStatusWhenDatabaseTransactionRollsBack() throws FirebaseAuthException {
        String uid = "failed-enable";
        when(userRepository.findByIdForUpdate(uid)).thenReturn(Optional.of(
                UserEntity.builder().id(uid).isActive(false).role(Role.STUDENT).build()));
        when(firebaseAuth.updateUser(any(UserRecord.UpdateRequest.class))).thenReturn(mock(UserRecord.class));
        when(userService.setActive(uid, true)).thenReturn(null);
        TransactionSynchronizationManager.initSynchronization();
        try {
            AdminStudentListServiceImpl service =
                    new AdminStudentListServiceImpl(userRepository, courseRepository, groupRepository, groupMemberRepository, userService, firebaseAuth, firebaseStatusSyncQueueService);
            service.enableUser(uid);
            TransactionSynchronizationManager.getSynchronizations().forEach(
                    sync -> sync.afterCompletion(TransactionSynchronization.STATUS_ROLLED_BACK));
        } finally {
            TransactionSynchronizationManager.clearSynchronization();
        }

        verify(firebaseAuth).updateUser(any(UserRecord.UpdateRequest.class));
        verify(firebaseStatusSyncQueueService).enqueue(eq(uid), eq(true), anyString());
    }

    @Test
    void firebaseStatusSyncQueue_persistsPendingRepair() {
        new FirebaseStatusSyncQueueService(firebaseStatusSyncRepository)
                .enqueue("unreconciled-disable", false, "transaction rollback");

        verify(firebaseStatusSyncRepository).save(argThat(sync ->
                "unreconciled-disable".equals(sync.getUid()) && !sync.getDesiredDisabled()));
    }

    @Test
    void reconcilePendingFirebaseStatus_deletesCompletedSync() throws FirebaseAuthException {
        FirebaseStatusSyncEntity pending = FirebaseStatusSyncEntity.pending("pending-user", true, "failed before");
        when(firebaseStatusSyncRepository.findTop100ByOrderByCreatedAtAsc()).thenReturn(List.of(pending));
        when(userRepository.findByIdForUpdate("pending-user")).thenReturn(Optional.of(
                UserEntity.builder().id("pending-user").isActive(true).build()));
        when(firebaseAuth.updateUser(any(UserRecord.UpdateRequest.class))).thenReturn(mock(UserRecord.class));

        new FirebaseStatusSyncReconciliationService(firebaseStatusSyncRepository, firebaseAuth, userRepository)
                .reconcilePendingStatuses();

        var request = ArgumentCaptor.forClass(UserRecord.UpdateRequest.class);
        verify(firebaseAuth).updateUser(request.capture());
        @SuppressWarnings("unchecked")
        var properties = (java.util.Map<String, Object>) ReflectionTestUtils.getField(request.getValue(), "properties");
        assertThat(properties).containsEntry("disableUser", false);
        verify(firebaseStatusSyncRepository).delete(pending);
    }

    @Test
    void reconcilePendingFirebaseStatus_retainsSyncWhenRetryFails() throws FirebaseAuthException {
        FirebaseStatusSyncEntity pending = FirebaseStatusSyncEntity.pending("pending-user", false, "failed before");
        when(firebaseStatusSyncRepository.findTop100ByOrderByCreatedAtAsc()).thenReturn(List.of(pending));
        when(userRepository.findByIdForUpdate("pending-user")).thenReturn(Optional.of(
                UserEntity.builder().id("pending-user").isActive(false).build()));
        when(firebaseAuth.updateUser(any(UserRecord.UpdateRequest.class))).thenThrow(mock(FirebaseAuthException.class));

        new FirebaseStatusSyncReconciliationService(firebaseStatusSyncRepository, firebaseAuth, userRepository)
                .reconcilePendingStatuses();

        verify(firebaseStatusSyncRepository, never()).delete(pending);
    }

    @Test
    void uploadStudentList_appendsStudentsByDefaultWithoutRemovingExistingRoster() throws Exception {
        UUID courseId = UUID.randomUUID();
        CourseEntity course = CourseEntity.builder()
                .id(courseId)
                .enrolledMssv(List.of("SV-EXISTING"))
                .build();
        when(courseRepository.findById(courseId)).thenReturn(Optional.of(course));

        byte[] content;
        try (XSSFWorkbook workbook = new XSSFWorkbook(); ByteArrayOutputStream output = new ByteArrayOutputStream()) {
            var sheet = workbook.createSheet();
            sheet.createRow(0).createCell(0).setCellValue("MSSV");
            sheet.createRow(1).createCell(0).setCellValue("SV001");
            workbook.write(output);
            content = output.toByteArray();
        }
        MockMultipartFile file = new MockMultipartFile("file", "roster.xlsx",
                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", content);
        AdminStudentListServiceImpl service =
                new AdminStudentListServiceImpl(userRepository, courseRepository, groupRepository, groupMemberRepository, userService, firebaseAuth, firebaseStatusSyncQueueService);

        StudentListUploadResponse response = service.uploadStudentList(courseId, file, "append");

        assertThat(response.getSuccessCount()).isEqualTo(1);
        assertThat(course.getEnrolledMssv()).containsExactly("SV-EXISTING", "SV001");
        verify(courseRepository).save(course);
    }

    @Test
    void uploadStudentList_replaceModeRemovesStudentsMissingFromNewFile() throws Exception {
        UUID courseId = UUID.randomUUID();
        CourseEntity course = CourseEntity.builder()
                .id(courseId)
                .enrolledMssv(List.of("SV-EXISTING"))
                .build();
        when(courseRepository.findById(courseId)).thenReturn(Optional.of(course));

        byte[] content;
        try (XSSFWorkbook workbook = new XSSFWorkbook(); ByteArrayOutputStream output = new ByteArrayOutputStream()) {
            var sheet = workbook.createSheet();
            sheet.createRow(0).createCell(0).setCellValue("MSSV");
            sheet.createRow(1).createCell(0).setCellValue("SV001");
            workbook.write(output);
            content = output.toByteArray();
        }
        MockMultipartFile file = new MockMultipartFile("file", "roster.xlsx",
                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", content);
        AdminStudentListServiceImpl service =
                new AdminStudentListServiceImpl(userRepository, courseRepository, groupRepository, groupMemberRepository, userService, firebaseAuth, firebaseStatusSyncQueueService);

        service.uploadStudentList(courseId, file, "replace");

        assertThat(course.getEnrolledMssv()).containsExactly("SV001");
        verify(courseRepository).save(course);
    }

    @Test
    void uploadStudentList_withInvalidRows_doesNotReplaceExistingRoster() throws Exception {
        UUID courseId = UUID.randomUUID();
        CourseEntity course = CourseEntity.builder()
                .id(courseId)
                .enrolledMssv(List.of("SV-EXISTING"))
                .build();
        when(courseRepository.findById(courseId)).thenReturn(Optional.of(course));

        byte[] content;
        try (XSSFWorkbook workbook = new XSSFWorkbook(); ByteArrayOutputStream output = new ByteArrayOutputStream()) {
            var sheet = workbook.createSheet();
            sheet.createRow(0).createCell(0).setCellValue("MSSV");
            var valid = sheet.createRow(1);
            valid.createCell(0).setCellValue("SV001");
            valid.createCell(1).setCellValue("Valid Student");
            valid.createCell(2).setCellValue("C01");
            sheet.createRow(2).createCell(1).setCellValue("Missing MSSV");
            workbook.write(output);
            content = output.toByteArray();
        }
        MockMultipartFile file = new MockMultipartFile(
                "file",
                "roster.xlsx",
                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                content);
        AdminStudentListServiceImpl service =
                new AdminStudentListServiceImpl(userRepository, courseRepository, groupRepository, groupMemberRepository, userService, firebaseAuth, firebaseStatusSyncQueueService);

        StudentListUploadResponse response = service.uploadStudentList(courseId, file);

        assertThat(response.getSuccessCount()).isZero();
        assertThat(response.getFailedCount()).isEqualTo(1);
        assertThat(response.getFailedRows()).isNotEmpty();
        assertThat(course.getEnrolledMssv()).containsExactly("SV-EXISTING");
        verify(userService, never()).upsertStudentRoster(any(), any(), any(), any(), any());
        verify(courseRepository, never()).save(course);
    }

    @Test
    void uploadStudentList_withDuplicateMssv_rejectsBatchAtomically() throws Exception {
        UUID courseId = UUID.randomUUID();
        CourseEntity course = CourseEntity.builder().id(courseId).enrolledMssv(List.of("SV-EXISTING")).build();
        when(courseRepository.findById(courseId)).thenReturn(Optional.of(course));
        byte[] content;
        try (XSSFWorkbook workbook = new XSSFWorkbook(); ByteArrayOutputStream output = new ByteArrayOutputStream()) {
            var sheet = workbook.createSheet();
            sheet.createRow(0).createCell(0).setCellValue("MSSV");
            sheet.createRow(1).createCell(0).setCellValue("SV001");
            sheet.createRow(2).createCell(0).setCellValue("SV001");
            workbook.write(output);
            content = output.toByteArray();
        }
        MockMultipartFile file = new MockMultipartFile("file", "roster.xlsx",
                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", content);
        AdminStudentListServiceImpl service =
                new AdminStudentListServiceImpl(userRepository, courseRepository, groupRepository, groupMemberRepository, userService, firebaseAuth, firebaseStatusSyncQueueService);

        StudentListUploadResponse response = service.uploadStudentList(courseId, file);

        assertThat(response.getSuccessCount()).isZero();
        assertThat(response.getFailedRows()).anyMatch(row -> row.contains("Duplicate MSSV"));
        verify(userService, never()).upsertStudentRoster(any(), any(), any(), any(), any());
        verify(courseRepository, never()).save(course);
    }
}
