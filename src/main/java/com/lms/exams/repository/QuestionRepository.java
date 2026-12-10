package com.lms.exams.repository;
import com.lms.exams.entity.Question; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface QuestionRepository extends JpaRepository<Question,UUID> { List<Question> findByExam_IdOrderByPosition(UUID examId); }
