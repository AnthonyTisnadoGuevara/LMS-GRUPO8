package com.lms.materials.repository;
import com.lms.materials.entity.Material; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface MaterialRepository extends JpaRepository<Material,UUID> { List<Material> findByCourse_IdAndDeletedAtIsNullOrderByCreatedAtDesc(UUID courseId); }
