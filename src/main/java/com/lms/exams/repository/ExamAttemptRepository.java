package com.lms.exams.repository;
import com.lms.exams.entity.ExamAttempt; import org.springframework.data.jpa.repository.*; import org.springframework.data.repository.query.Param; import jakarta.persistence.LockModeType; import java.util.*;
import com.lms.common.AcademicEnums.AttemptStatus; import org.springframework.data.domain.*;
import org.springframework.data.repository.query.Param;
public interface ExamAttemptRepository extends JpaRepository<ExamAttempt,UUID> {
 List<ExamAttempt> findByStudent_IdAndExam_Id(UUID studentId,UUID examId);
 Optional<ExamAttempt> findFirstByExam_IdAndStudent_IdAndStatus(UUID examId,UUID studentId,AttemptStatus status);
 Page<ExamAttempt> findByExam_Id(UUID examId,Pageable pageable);
 long countByExam_Id(UUID examId);
 long countByExam_IdAndStatus(UUID examId,AttemptStatus status);
 @Query("select count(distinct a.student.id) from ExamAttempt a where a.exam.id=:examId") long countDistinctStudentsByExam(@Param("examId") UUID examId);
 @Query("select avg(a.score) from ExamAttempt a where a.exam.id=:examId and a.status=:status") java.math.BigDecimal averageScoreByExam(@Param("examId") UUID examId,@Param("status") AttemptStatus status);
 @Query("select count(distinct a.attempt.id) from ExamAnswer a join a.attempt t where t.exam.id=:examId and a.question.type=:questionType and a.answerText is not null and a.gradedAt is null") long countPendingManualByExam(@Param("examId") UUID examId,@Param("questionType") com.lms.common.AcademicEnums.QuestionType questionType);
 boolean existsByExam_Id(UUID examId);
 @Lock(LockModeType.PESSIMISTIC_WRITE) @Query("select a from ExamAttempt a where a.id=:id") Optional<ExamAttempt> lockById(@Param("id") UUID id);
}
