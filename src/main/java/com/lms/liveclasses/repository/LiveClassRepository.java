package com.lms.liveclasses.repository;
import com.lms.liveclasses.entity.LiveClass; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface LiveClassRepository extends JpaRepository<LiveClass,UUID> { List<LiveClass> findByCourse_IdOrderByStartsAt(UUID courseId); }
