package com.lms.grades.repository;
import com.lms.grades.entity.Grade; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface GradeRepository extends JpaRepository<Grade,UUID> { List<Grade> findByStudent_IdOrderByCreatedAtDesc(UUID studentId); List<Grade> findByCourse_IdOrderByCreatedAtDesc(UUID courseId); List<Grade> findByCourse_IdAndStudent_IdOrderByCreatedAtDesc(UUID courseId,UUID studentId); }
