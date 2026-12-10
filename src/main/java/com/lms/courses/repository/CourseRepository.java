package com.lms.courses.repository;
import com.lms.courses.entity.Course; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface CourseRepository extends JpaRepository<Course,UUID> {
 boolean existsByCodeIgnoreCase(String code);
 List<Course> findDistinctByTeachers_Id(UUID teacherId);
 boolean existsByIdAndTeachers_Id(UUID courseId,UUID teacherId);
}
