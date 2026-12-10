package com.lms.exams.repository;
import com.lms.exams.entity.*; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface ExamAnswerOptionRepository extends JpaRepository<ExamAnswerOption,ExamAnswerOptionId> { void deleteByAnswer_Id(UUID answerId); List<ExamAnswerOption> findByAnswer_Id(UUID answerId); }
