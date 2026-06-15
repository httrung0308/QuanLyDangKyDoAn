package com.doan.backend.modules.course.repository;

import com.doan.backend.modules.course.entity.CourseEntity;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.UUID;

/**
 * Module-private by convention: only {@code modules.course} service layer may
 * reference this repository. Other modules go through {@code CourseService}.
 */
@Repository
public interface CourseRepository extends JpaRepository<CourseEntity, UUID> {

    boolean existsByCodeAndSemesterAndAcademicYear(String code, String semester, String academicYear);

    @Query("""
            SELECT DISTINCT c FROM CourseEntity c
            WHERE (:semester IS NULL OR c.semester = :semester)
              AND (:academicYear IS NULL OR c.academicYear = :academicYear)
              AND (:status IS NULL OR c.status = :status)
            """)
    Page<CourseEntity> search(@Param("semester") String semester,
                              @Param("academicYear") String academicYear,
                              @Param("status") String status,
                              Pageable pageable);

    @Query("""
            SELECT DISTINCT c FROM CourseEntity c
            JOIN c.lecturerIds lid
            WHERE lid = :lecturerId
              AND (:semester IS NULL OR c.semester = :semester)
              AND (:academicYear IS NULL OR c.academicYear = :academicYear)
            """)
    Page<CourseEntity> findByLecturerId(@Param("lecturerId") String lecturerId,
                                        @Param("semester") String semester,
                                        @Param("academicYear") String academicYear,
                                        Pageable pageable);

    @Query("""
            SELECT DISTINCT c FROM CourseEntity c
            JOIN c.lecturerIds lid
            WHERE lid = :lecturerId
              AND c.status = :status
              AND (:semester IS NULL OR c.semester = :semester)
              AND (:academicYear IS NULL OR c.academicYear = :academicYear)
            """)
    Page<CourseEntity> findByLecturerIdAndStatus(@Param("lecturerId") String lecturerId,
                                                 @Param("status") String status,
                                                 @Param("semester") String semester,
                                                 @Param("academicYear") String academicYear,
                                                 Pageable pageable);

    @Query("""
            SELECT DISTINCT c FROM CourseEntity c
            WHERE c.status = 'active'
              AND FUNCTION('array_position', c.enrolledMssv, :mssv) > 0
              AND (:semester IS NULL OR c.semester = :semester)
              AND (:academicYear IS NULL OR c.academicYear = :academicYear)
            """)
    Page<CourseEntity> findForStudentMssv(@Param("mssv") String mssv,
                                          @Param("semester") String semester,
                                          @Param("academicYear") String academicYear,
                                          Pageable pageable);

    @Query("SELECT COUNT(c) FROM CourseEntity c WHERE c.status = 'active'")
    long countActive();
}
