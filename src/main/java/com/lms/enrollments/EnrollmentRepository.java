package com.lms.enrollments;
import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
import org.springframework.data.domain.Page; import org.springframework.data.domain.Pageable;
import com.lms.common.AcademicEnums.EnrollmentStatus;
public interface EnrollmentRepository extends JpaRepository<Enrollment,UUID> {
 Optional<Enrollment> findByCourse_IdAndStudent_Id(UUID courseId,UUID studentId);
 List<Enrollment> findByCourse_IdAndStatus(UUID courseId,EnrollmentStatus status);
 List<Enrollment> findByStudent_IdAndStatus(UUID studentId,EnrollmentStatus status);
 boolean existsByCourse_IdAndStudent_IdAndStatus(UUID courseId,UUID studentId,EnrollmentStatus status);
 long countByStatus(EnrollmentStatus status);
 Page<Enrollment> findByCourse_IdAndStatus(UUID courseId,EnrollmentStatus status,Pageable pageable);
}
