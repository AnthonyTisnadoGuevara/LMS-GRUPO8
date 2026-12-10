package com.lms.exams.repository;
import com.lms.exams.entity.ExamAnswer; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface ExamAnswerRepository extends JpaRepository<ExamAnswer,UUID> { List<ExamAnswer> findByAttempt_Id(UUID attemptId); Optional<ExamAnswer> findByAttempt_IdAndQuestion_Id(UUID attemptId,UUID questionId); }
