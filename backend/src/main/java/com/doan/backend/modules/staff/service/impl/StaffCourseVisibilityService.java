package com.doan.backend.modules.staff.service.impl;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.course.entity.CourseEntity;
import com.doan.backend.modules.course.repository.CourseRepository;
import com.doan.backend.security.FirebaseUserPrincipal;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.UUID;

@Component
@RequiredArgsConstructor
class StaffCourseVisibilityService {

    private final CourseRepository courseRepository;

    CourseEntity requireVisibleCourse(UUID courseId, FirebaseUserPrincipal principal) {
        CourseEntity course = courseRepository.findById(courseId)
                .orElseThrow(() -> new AppException(ErrorCode.COURSE_NOT_FOUND));
        if (principal.getRole() == Role.ADMIN || course.getLecturerIds().contains(principal.getUid())) {
            return course;
        }
        throw new AppException(ErrorCode.COURSE_NOT_LECTURER);
    }
}
