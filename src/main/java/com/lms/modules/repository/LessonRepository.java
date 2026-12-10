package com.lms.modules.repository;
import com.lms.modules.entity.Lesson; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface LessonRepository extends JpaRepository<Lesson,UUID> { List<Lesson> findByModule_IdOrderByPosition(UUID moduleId); }
