package com.doan.backend.modules.course.service.impl;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.course.dto.CourseMilestoneDto;
import com.doan.backend.modules.course.dto.request.CreateCourseRequest;
import com.doan.backend.modules.course.dto.request.UpdateCourseRequest;
import com.doan.backend.modules.course.dto.response.CourseResponse;
import com.doan.backend.modules.course.dto.response.CourseSummaryResponse;
import com.doan.backend.modules.course.entity.CourseEntity;
import com.doan.backend.modules.course.entity.CourseStatus;
import com.doan.backend.modules.course.mapper.CourseMapper;
import com.doan.backend.modules.course.repository.CourseRepository;
import com.doan.backend.modules.course.service.CourseService;
import com.doan.backend.modules.user.dto.response.UserResponse;
import com.doan.backend.modules.user.service.UserService;
import com.doan.backend.security.FirebaseUserPrincipal;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class CourseServiceImpl implements CourseService {

    private final CourseRepository courseRepository;
    private final CourseMapper courseMapper;
    private final UserService userService;

    @Override
    @Transactional
    public CourseResponse create(CreateCourseRequest request, FirebaseUserPrincipal principal) {
        if (courseRepository.existsByCodeAndSemesterAndAcademicYear(
                request.getCode(), request.getSemester(), request.getAcademicYear())) {
            throw new AppException(ErrorCode.COURSE_CODE_DUPLICATE);
        }
        validateGroupSize(request.getMinGroupSize(), request.getMaxGroupSize());
        String faculty = normalizeFaculty(request.getFaculty());

        CourseEntity entity = courseMapper.toEntity(request);
        entity.setId(UUID.randomUUID());
        entity.setStatus(CourseStatus.ACTIVE);
        entity.setFaculty(faculty);
        entity.setMinGroupSize(request.getMinGroupSize() == null ? 2 : request.getMinGroupSize());
        entity.setMaxGroupSize(request.getMaxGroupSize() == null ? 5 : request.getMaxGroupSize());
        entity.setAllowCustomTopic(request.getAllowCustomTopic() == null ? false : request.getAllowCustomTopic());
        entity.setMilestones(normalizeMilestones(request.getMilestones()));
        entity.setEnrolledClasses(request.getEnrolledClasses() == null ? new ArrayList<>() : request.getEnrolledClasses());
        entity.setEnrolledMssv(normalizeMssvList(request.getEnrolledMssv()));
        entity.setLecturerIds(resolveLecturerIds(request.getLecturerIds(), faculty));

        return courseMapper.toResponse(courseRepository.save(entity));
    }

    @Override
    @Transactional
    public CourseResponse update(UUID id, UpdateCourseRequest request, FirebaseUserPrincipal principal) {
        CourseEntity entity = courseRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.COURSE_NOT_FOUND));
        requireAdminOrLecturerOfCourse(principal, entity);

        if (request.getName() != null) entity.setName(request.getName());
        if (request.getSemester() != null) entity.setSemester(request.getSemester());
        if (request.getAcademicYear() != null) entity.setAcademicYear(request.getAcademicYear());
        if (request.getFaculty() != null) {
            if (principal.getRole() != Role.ADMIN) {
                throw new AppException(ErrorCode.ACCESS_DENIED);
            }
            entity.setFaculty(normalizeFaculty(request.getFaculty()));
        }
        if (request.getMinGroupSize() != null) entity.setMinGroupSize(request.getMinGroupSize());
        if (request.getMaxGroupSize() != null) entity.setMaxGroupSize(request.getMaxGroupSize());
        if (request.getAllowCustomTopic() != null) entity.setAllowCustomTopic(request.getAllowCustomTopic());
        if (request.getMilestones() != null) entity.setMilestones(normalizeMilestones(request.getMilestones()));
        if (request.getEnrolledMssv() != null) entity.setEnrolledMssv(normalizeMssvList(request.getEnrolledMssv()));
        if (request.getStatus() != null) {
            requireValidStatus(request.getStatus());
            entity.setStatus(request.getStatus());
        }
        validateGroupSize(entity.getMinGroupSize(), entity.getMaxGroupSize());

        if (request.getLecturerIds() != null) {
            // Only admin can swap the lecturer roster wholesale.
            if (principal.getRole() != Role.ADMIN) {
                throw new AppException(ErrorCode.ACCESS_DENIED);
            }
            entity.setLecturerIds(resolveLecturerIds(request.getLecturerIds(), entity.getFaculty()));
        }

        return courseMapper.toResponse(courseRepository.save(entity));
    }

    @Override
    @Transactional
    public void delete(UUID id, FirebaseUserPrincipal principal) {
        if (principal.getRole() != Role.ADMIN) {
            throw new AppException(ErrorCode.ACCESS_DENIED);
        }
        if (!courseRepository.existsById(id)) {
            throw new AppException(ErrorCode.COURSE_NOT_FOUND);
        }
        courseRepository.deleteById(id);
    }

    @Override
    @Transactional(readOnly = true)
    public CourseResponse get(UUID id) {
        return courseMapper.toResponse(loadOrThrow(id));
    }

    @Override
    @Transactional(readOnly = true)
    public CourseResponse get(UUID id, FirebaseUserPrincipal principal) {
        CourseEntity entity = loadOrThrow(id);
        requireVisibleCourse(principal, entity);
        return courseMapper.toResponse(entity);
    }

    @Override
    @Transactional(readOnly = true)
    public Page<CourseSummaryResponse> list(String semester, String academicYear, Pageable pageable, FirebaseUserPrincipal principal) {
        Page<CourseEntity> page;
        if (principal.getRole() == Role.STUDENT) {
            // Students see only active courses whose enrolled_mssv contains their MSSV.
            UserResponse me = userService.getByUid(principal.getUid());
            if (me.getMssv() == null || me.getMssv().isBlank()) {
                return Page.empty(pageable);
            }
            page = courseRepository.findForStudentMssv(me.getMssv(), semester, academicYear, pageable);
        } else if (principal.getRole() == Role.LECTURER) {
            page = courseRepository.findByLecturerId(principal.getUid(), semester, academicYear, pageable);
        } else {
            page = courseRepository.search(semester, academicYear, null, pageable);
        }
        return page.map(courseMapper::toSummary);
    }

    @Override
    @Transactional
    public void enrollStudents(UUID id, List<String> mssvList, FirebaseUserPrincipal principal, String mode) {
        if (mssvList == null) {
            throw new AppException(ErrorCode.ENROLLED_CLASS_INVALID);
        }
        CourseEntity entity = loadOrThrow(id);
        requireAdminOrLecturerOfCourse(principal, entity);
        entity.setEnrolledMssv(resolveEnrolledMssv(entity.getEnrolledMssv(), mssvList, isReplaceMode(mode)));
        courseRepository.save(entity);
    }

    @Override
    @Transactional(readOnly = true)
    public List<UserResponse> getEnrolledStudents(UUID id, FirebaseUserPrincipal principal) {
        CourseEntity entity = loadOrThrow(id);
        requireAdminOrLecturerOfCourse(principal, entity);
        List<String> enrolledMssv = normalizeMssvList(entity.getEnrolledMssv());
        Map<String, UserResponse> studentsByMssv = userService.getStudentsByMssv(enrolledMssv);
        return enrolledMssv.stream()
                .map(mssv -> studentsByMssv.getOrDefault(
                        mssv,
                        UserResponse.builder()
                                .displayName("Chưa có hồ sơ")
                                .role(Role.STUDENT)
                                .mssv(mssv)
                                .isActive(false)
                                .build()
                ))
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public boolean isLecturerOfCourse(UUID courseId, String userId) {
        return courseRepository.findById(courseId)
                .map(c -> c.getLecturerIds().contains(userId))
                .orElse(false);
    }

    @Override
    @Transactional(readOnly = true)
    public boolean mssvIsEnrolled(UUID courseId, String mssv) {
        if (mssv == null || mssv.isBlank()) return false;
        return courseRepository.findById(courseId)
                .map(c -> c.getEnrolledMssv().contains(mssv.trim()))
                .orElse(false);
    }

    // ----- helpers -------------------------------------------------------

    private CourseEntity loadOrThrow(UUID id) {
        return courseRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.COURSE_NOT_FOUND));
    }

    private void requireAdminOrLecturerOfCourse(FirebaseUserPrincipal principal, CourseEntity course) {
        if (principal.getRole() == Role.ADMIN) return;
        if (principal.getRole() == Role.LECTURER && course.getLecturerIds().contains(principal.getUid())) return;
        throw new AppException(ErrorCode.COURSE_NOT_LECTURER);
    }

    private void requireVisibleCourse(FirebaseUserPrincipal principal, CourseEntity course) {
        if (principal.getRole() == Role.ADMIN) return;
        if (principal.getRole() == Role.LECTURER && course.getLecturerIds().contains(principal.getUid())) return;
        if (principal.getRole() == Role.STUDENT) {
            UserResponse me = userService.getByUid(principal.getUid());
            if (me.getMssv() != null && course.getEnrolledMssv().contains(me.getMssv())) {
                return;
            }
        }
        throw new AppException(ErrorCode.ACCESS_DENIED);
    }

    private void validateGroupSize(Integer min, Integer max) {
        int actualMin = (min == null) ? 2 : min;
        int actualMax = (max == null) ? 5 : max;
        if (actualMin < 1 || actualMax < actualMin) {
            throw new AppException(ErrorCode.VALIDATION_FAILED, "Invalid group size range");
        }
    }

    private void requireValidStatus(String status) {
        if (!CourseStatus.ACTIVE.equals(status) && !CourseStatus.ARCHIVED.equals(status)) {
            throw new AppException(ErrorCode.VALIDATION_FAILED, "status must be 'active' or 'archived'");
        }
    }

    private String normalizeFaculty(String faculty) {
        if (faculty == null || faculty.isBlank()) {
            throw new AppException(ErrorCode.VALIDATION_FAILED, "faculty is required");
        }
        return faculty.trim();
    }

    private List<CourseMilestoneDto> normalizeMilestones(List<CourseMilestoneDto> milestones) {
        if (milestones == null) return new ArrayList<>();
        return milestones.stream()
                .filter(m -> m != null
                        && m.getWeekNumber() != null
                        && m.getWeekNumber() >= 1
                        && m.getTitle() != null
                        && !m.getTitle().isBlank())
                .map(m -> CourseMilestoneDto.builder()
                        .weekNumber(m.getWeekNumber())
                        .title(m.getTitle().trim())
                        .build())
                .sorted(java.util.Comparator.comparing(CourseMilestoneDto::getWeekNumber))
                .toList();
    }

    private List<String> normalizeMssvList(List<String> mssvList) {
        if (mssvList == null) return new ArrayList<>();
        return mssvList.stream()
                .filter(s -> s != null && !s.isBlank())
                .map(String::trim)
                .distinct()
                .toList();
    }

    private boolean isReplaceMode(String mode) {
        String normalized = mode == null ? "append" : mode.trim().toLowerCase(Locale.ROOT);
        if ("append".equals(normalized)) return false;
        if ("replace".equals(normalized)) return true;
        throw new AppException(ErrorCode.VALIDATION_FAILED, "Enrollment mode must be append or replace");
    }

    private List<String> resolveEnrolledMssv(List<String> currentMssv, List<String> incomingMssv, boolean replaceMode) {
        LinkedHashSet<String> merged = new LinkedHashSet<>();
        if (!replaceMode) {
            merged.addAll(normalizeMssvList(currentMssv));
        }
        merged.addAll(normalizeMssvList(incomingMssv));
        return new ArrayList<>(merged);
    }

    private Set<String> resolveLecturerIds(List<String> ids, String faculty) {
        if (ids == null || ids.isEmpty()) return new HashSet<>();
        Set<String> uniqueIds = new HashSet<>();
        for (String uid : ids) {
            if (uid == null || uid.isBlank()) {
                throw new AppException(ErrorCode.LECTURER_INVALID, "Not a valid lecturer: " + uid);
            }
            uniqueIds.add(uid.trim());
        }
        if (uniqueIds.size() > 1) {
            throw new AppException(ErrorCode.VALIDATION_FAILED, "Only one lecturer can be assigned to a course");
        }
        for (String uid : uniqueIds) {
            UserResponse lecturer = userService.getByUid(uid);
            if (lecturer.getRole() != Role.LECTURER) {
                throw new AppException(ErrorCode.LECTURER_INVALID, "Not a valid lecturer: " + uid);
            }
            if (lecturer.getFaculty() == null || !lecturer.getFaculty().equals(faculty)) {
                throw new AppException(ErrorCode.LECTURER_INVALID,
                        "Lecturer must belong to course faculty: " + uid);
            }
        }
        return uniqueIds;
    }
}
