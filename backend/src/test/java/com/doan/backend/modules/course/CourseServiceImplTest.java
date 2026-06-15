package com.doan.backend.modules.course;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.course.dto.CourseMilestoneDto;
import com.doan.backend.modules.course.dto.request.CreateCourseRequest;
import com.doan.backend.modules.course.dto.request.UpdateCourseRequest;
import com.doan.backend.modules.course.dto.response.CourseResponse;
import com.doan.backend.modules.course.entity.CourseEntity;
import com.doan.backend.modules.course.mapper.CourseMapper;
import com.doan.backend.modules.course.repository.CourseRepository;
import com.doan.backend.modules.course.service.impl.CourseServiceImpl;
import com.doan.backend.modules.user.dto.response.UserResponse;
import com.doan.backend.modules.user.service.UserService;
import com.doan.backend.security.FirebaseUserPrincipal;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.springframework.data.domain.PageRequest;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class CourseServiceImplTest {

    @Mock
    private CourseRepository courseRepository;
    @Mock
    private CourseMapper courseMapper;
    @Mock
    private UserService userService;

    @InjectMocks
    private CourseServiceImpl courseService;

    @Test
    void create_moreThanOneLecturer_throwsValidationBeforeUserLookup() {
        CreateCourseRequest request = new CreateCourseRequest();
        request.setName("Mobile Development");
        request.setCode("MOB101");
        request.setSemester("HK1");
        request.setAcademicYear("2026-2027");
        request.setFaculty("Khoa Công nghệ Thông tin");
        request.setLecturerIds(List.of("lecturer-a", "lecturer-b"));
        FirebaseUserPrincipal admin = new FirebaseUserPrincipal("admin", "admin@test.com", Role.ADMIN);

        when(courseRepository.existsByCodeAndSemesterAndAcademicYear("MOB101", "HK1", "2026-2027"))
                .thenReturn(false);
        when(courseMapper.toEntity(request)).thenReturn(CourseEntity.builder().build());

        assertThatThrownBy(() -> courseService.create(request, admin))
                .isInstanceOf(AppException.class)
                .satisfies(error -> assertThat(((AppException) error).getErrorCode())
                        .isEqualTo(ErrorCode.VALIDATION_FAILED));
        verifyNoInteractions(userService);
    }

    @Test
    void update_lecturerCanReplaceMilestonesWhenAdminOnlyFieldsAreOmitted() {
        UUID courseId = UUID.randomUUID();
        CourseEntity entity = CourseEntity.builder()
                .id(courseId)
                .faculty("Khoa Công nghệ Thông tin")
                .lecturerIds(Set.of("lecturer-a"))
                .minGroupSize(3)
                .maxGroupSize(3)
                .build();
        CourseMilestoneDto milestone = CourseMilestoneDto.builder()
                .weekNumber(4)
                .title("Báo cáo tiến độ")
                .build();
        UpdateCourseRequest request = UpdateCourseRequest.builder()
                .milestones(List.of(milestone))
                .build();
        FirebaseUserPrincipal lecturer = new FirebaseUserPrincipal(
                "lecturer-a",
                "lecturer@test.com",
                Role.LECTURER
        );

        when(courseRepository.findById(courseId)).thenReturn(Optional.of(entity));
        when(courseRepository.save(entity)).thenReturn(entity);
        when(courseMapper.toResponse(entity)).thenReturn(CourseResponse.builder().id(courseId).build());

        courseService.update(courseId, request, lecturer);

        assertThat(entity.getMilestones()).containsExactly(milestone);
    }

    @Test
    void update_lecturerCannotChangeFaculty() {
        UUID courseId = UUID.randomUUID();
        CourseEntity entity = CourseEntity.builder()
                .id(courseId)
                .faculty("Khoa Công nghệ Thông tin")
                .lecturerIds(Set.of("lecturer-a"))
                .minGroupSize(3)
                .maxGroupSize(3)
                .build();
        UpdateCourseRequest request = UpdateCourseRequest.builder()
                .faculty("Khoa Kinh tế")
                .build();
        FirebaseUserPrincipal lecturer = new FirebaseUserPrincipal(
                "lecturer-a",
                "lecturer@test.com",
                Role.LECTURER
        );

        when(courseRepository.findById(courseId)).thenReturn(Optional.of(entity));

        assertThatThrownBy(() -> courseService.update(courseId, request, lecturer))
                .isInstanceOf(AppException.class)
                .satisfies(error -> assertThat(((AppException) error).getErrorCode())
                        .isEqualTo(ErrorCode.ACCESS_DENIED));
    }

    @Test
    void update_assignedLecturerCanArchiveCourseWithStatusOnlyRequest() {
        UUID courseId = UUID.randomUUID();
        CourseEntity entity = CourseEntity.builder()
                .id(courseId)
                .faculty("Khoa Công nghệ Thông tin")
                .lecturerIds(Set.of("lecturer-a"))
                .minGroupSize(3)
                .maxGroupSize(3)
                .status("active")
                .build();
        UpdateCourseRequest request = UpdateCourseRequest.builder()
                .status("archived")
                .build();
        FirebaseUserPrincipal lecturer = new FirebaseUserPrincipal(
                "lecturer-a",
                "lecturer@test.com",
                Role.LECTURER
        );

        when(courseRepository.findById(courseId)).thenReturn(Optional.of(entity));
        when(courseRepository.save(entity)).thenReturn(entity);
        when(courseMapper.toResponse(entity)).thenReturn(CourseResponse.builder().id(courseId).build());

        courseService.update(courseId, request, lecturer);

        assertThat(entity.getStatus()).isEqualTo("archived");
    }

    @Test
    void update_invalidCourseStatusThrowsValidationError() {
        UUID courseId = UUID.randomUUID();
        CourseEntity entity = CourseEntity.builder()
                .id(courseId)
                .faculty("Khoa Công nghệ Thông tin")
                .lecturerIds(Set.of("lecturer-a"))
                .minGroupSize(3)
                .maxGroupSize(3)
                .status("active")
                .build();
        UpdateCourseRequest request = UpdateCourseRequest.builder()
                .status("deleted")
                .build();
        FirebaseUserPrincipal lecturer = new FirebaseUserPrincipal(
                "lecturer-a",
                "lecturer@test.com",
                Role.LECTURER
        );

        when(courseRepository.findById(courseId)).thenReturn(Optional.of(entity));

        assertThatThrownBy(() -> courseService.update(courseId, request, lecturer))
                .isInstanceOf(AppException.class)
                .satisfies(error -> assertThat(((AppException) error).getErrorCode())
                        .isEqualTo(ErrorCode.VALIDATION_FAILED));
    }

    @Test
    void enrollStudents_appendsMssvListByDefaultWithoutRemovingExistingStudents() {
        UUID courseId = UUID.randomUUID();
        CourseEntity entity = CourseEntity.builder()
                .id(courseId)
                .faculty("Khoa Công nghệ Thông tin")
                .lecturerIds(Set.of("lecturer-a"))
                .minGroupSize(3)
                .maxGroupSize(3)
                .enrolledMssv(List.of("old"))
                .build();
        FirebaseUserPrincipal lecturer = new FirebaseUserPrincipal(
                "lecturer-a",
                "lecturer@test.com",
                Role.LECTURER
        );

        when(courseRepository.findById(courseId)).thenReturn(Optional.of(entity));

        courseService.enrollStudents(courseId, List.of(" 2001 ", "2002", "2001"), lecturer);

        assertThat(entity.getEnrolledMssv()).containsExactly("old", "2001", "2002");
        verify(courseRepository).save(entity);
    }

    @Test
    void enrollStudents_replaceModeReplacesMssvListWhenExplicitlyRequested() {
        UUID courseId = UUID.randomUUID();
        CourseEntity entity = CourseEntity.builder()
                .id(courseId)
                .faculty("Khoa Công nghệ Thông tin")
                .lecturerIds(Set.of("lecturer-a"))
                .minGroupSize(3)
                .maxGroupSize(3)
                .enrolledMssv(List.of("old"))
                .build();
        FirebaseUserPrincipal lecturer = new FirebaseUserPrincipal(
                "lecturer-a",
                "lecturer@test.com",
                Role.LECTURER
        );

        when(courseRepository.findById(courseId)).thenReturn(Optional.of(entity));

        courseService.enrollStudents(courseId, List.of(" 2001 ", "2002", "2001"), lecturer, "replace");

        assertThat(entity.getEnrolledMssv()).containsExactly("2001", "2002");
        verify(courseRepository).save(entity);
    }

    @Test
    void getEnrolledStudents_returnsStudentsInCourseMssvOrderWithMissingPlaceholders() {
        UUID courseId = UUID.randomUUID();
        CourseEntity entity = CourseEntity.builder()
                .id(courseId)
                .faculty("Khoa Công nghệ Thông tin")
                .lecturerIds(Set.of("lecturer-a"))
                .enrolledMssv(List.of(" 2001 ", "2002"))
                .build();
        FirebaseUserPrincipal lecturer = new FirebaseUserPrincipal(
                "lecturer-a",
                "lecturer@test.com",
                Role.LECTURER
        );
        UserResponse existingStudent = UserResponse.builder()
                .id("student-a")
                .displayName("Nguyen Van A")
                .role(Role.STUDENT)
                .mssv("2001")
                .build();

        when(courseRepository.findById(courseId)).thenReturn(Optional.of(entity));
        when(userService.getStudentsByMssv(List.of("2001", "2002")))
                .thenReturn(java.util.Map.of("2001", existingStudent));

        List<UserResponse> students = courseService.getEnrolledStudents(courseId, lecturer);

        assertThat(students).extracting(UserResponse::getMssv)
                .containsExactly("2001", "2002");
        assertThat(students.get(0).getDisplayName()).isEqualTo("Nguyen Van A");
        assertThat(students.get(1).getDisplayName()).isEqualTo("Chưa có hồ sơ");
    }

    @Test
    void getEnrolledStudents_studentCannotViewCourseRoster() {
        UUID courseId = UUID.randomUUID();
        CourseEntity entity = CourseEntity.builder()
                .id(courseId)
                .faculty("Khoa Công nghệ Thông tin")
                .lecturerIds(Set.of("lecturer-a"))
                .enrolledMssv(List.of("2001"))
                .build();
        FirebaseUserPrincipal student = new FirebaseUserPrincipal(
                "student-a",
                "student@test.com",
                Role.STUDENT
        );

        when(courseRepository.findById(courseId)).thenReturn(Optional.of(entity));

        assertThatThrownBy(() -> courseService.getEnrolledStudents(courseId, student))
                .isInstanceOf(AppException.class)
                .satisfies(error -> assertThat(((AppException) error).getErrorCode())
                        .isEqualTo(ErrorCode.COURSE_NOT_LECTURER));
    }

    @Test
    void list_studentUsesMssvNotClassNameForCourseVisibility() {
        FirebaseUserPrincipal student = new FirebaseUserPrincipal(
                "student-a",
                "student@test.com",
                Role.STUDENT
        );
        UserResponse me = UserResponse.builder()
                .id("student-a")
                .mssv("2001000001")
                .className("14")
                .build();
        PageRequest pageable = PageRequest.of(0, 20);

        when(userService.getByUid("student-a")).thenReturn(me);
        when(courseRepository.findForStudentMssv("2001000001", null, null, pageable))
                .thenReturn(org.springframework.data.domain.Page.empty(pageable));

        courseService.list(null, null, pageable, student);

        verify(courseRepository).findForStudentMssv("2001000001", null, null, pageable);
    }
}
