package com.lms.assignments.repository;
import com.lms.assignments.entity.Submission; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
import org.springframework.data.repository.query.Param; import org.springframework.data.jpa.repository.Query; import com.lms.common.AcademicEnums.SubmissionStatus;
public interface SubmissionRepository extends JpaRepository<Submission,UUID> {
 List<Submission> findByAssignment_IdOrderBySubmittedAt(UUID assignmentId);
 Optional<Submission> findByAssignment_IdAndStudent_Id(UUID assignmentId,UUID studentId);
 Optional<Submission> findFirstByAssignment_IdAndStudent_IdOrderByAttemptNumberDesc(UUID assignmentId,UUID studentId);
 List<Submission> findByStudent_IdOrderBySubmittedAtDesc(UUID studentId);
 long countByAssignment_IdAndStudent_Id(UUID assignmentId,UUID studentId);
 long countByAssignment_Id(UUID assignmentId);
 long countByAssignment_IdAndStatus(UUID assignmentId,SubmissionStatus status);
 @Query("select count(distinct s.student.id) from Submission s where s.assignment.id=:assignmentId") long countDistinctStudentsByAssignment(@Param("assignmentId") UUID assignmentId);
}
