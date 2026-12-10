package com.lms.exams.repository;
import com.lms.exams.entity.Exam; import org.springframework.data.jpa.repository.*; import org.springframework.data.repository.query.Param; import jakarta.persistence.LockModeType; import java.util.*;
public interface ExamRepository extends JpaRepository<Exam,UUID> {
 List<Exam> findByCourse_IdOrderByOpensAt(UUID courseId);
 @Lock(LockModeType.PESSIMISTIC_WRITE) @Query("select e from Exam e where e.id=:id") Optional<Exam> lockById(@Param("id") UUID id);
}
