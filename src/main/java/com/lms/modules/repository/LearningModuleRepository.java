package com.lms.modules.repository;
import com.lms.modules.entity.LearningModule; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface LearningModuleRepository extends JpaRepository<LearningModule,UUID> { List<LearningModule> findByCourse_IdOrderByPosition(UUID courseId); }
