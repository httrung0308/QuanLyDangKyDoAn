package com.doan.backend.modules.course.service;

import com.doan.backend.modules.course.dto.request.CreateCourseRequest;
import com.doan.backend.modules.course.dto.request.UpdateCourseRequest;
import com.doan.backend.modules.course.dto.response.CourseResponse;
import com.doan.backend.modules.course.dto.response.CourseSummaryResponse;
import com.doan.backend.modules.user.dto.response.UserResponse;
import com.doan.backend.security.FirebaseUserPrincipal;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import java.util.List;
import java.util.UUID;

/**
 * Public entry point for the course module. Cross-module callers (e.g. topic,
 * registration) must depend on this interface — never import course.entity or
 * course.repository directly.
 */
public interface CourseService {

    CourseResponse create(CreateCourseRequest request, FirebaseUserPrincipal principal);

    CourseResponse update(UUID id, UpdateCourseRequest request, FirebaseUserPrincipal principal);

    void delete(UUID id, FirebaseUserPrincipal principal);

    CourseResponse get(UUID id);

    CourseResponse get(UUID id, FirebaseUserPrincipal principal);

    Page<CourseSummaryResponse> list(String semester, String academicYear, Pageable pageable, FirebaseUserPrincipal principal);

    void enrollStudents(UUID id, List<String> mssvList, FirebaseUserPrincipal principal, String mode);

    default void enrollStudents(UUID id, List<String> mssvList, FirebaseUserPrincipal principal) {
        enrollStudents(id, mssvList, principal, "append");
    }

    List<UserResponse> getEnrolledStudents(UUID id, FirebaseUserPrincipal principal);

    /** Cross-module: topic registration uses this to validate course membership. */
    boolean isLecturerOfCourse(UUID courseId, String userId);

    /** Cross-module: registration validates that the student's MSSV is enrolled. */
    boolean mssvIsEnrolled(UUID courseId, String mssv);
}
