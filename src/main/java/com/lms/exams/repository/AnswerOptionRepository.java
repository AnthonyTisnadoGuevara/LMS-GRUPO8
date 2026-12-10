package com.lms.exams.repository;
import com.lms.exams.entity.AnswerOption; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface AnswerOptionRepository extends JpaRepository<AnswerOption,UUID> { List<AnswerOption> findByQuestion_IdOrderByPosition(UUID questionId); }
