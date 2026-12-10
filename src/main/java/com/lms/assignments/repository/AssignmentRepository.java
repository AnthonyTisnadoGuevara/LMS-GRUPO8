package com.lms.assignments.repository;
import com.lms.assignments.entity.Assignment; import org.springframework.data.jpa.repository.*; import org.springframework.data.repository.query.Param; import jakarta.persistence.LockModeType; import java.util.*;
public interface AssignmentRepository extends JpaRepository<Assignment,UUID> {
 List<Assignment> findByCourse_IdOrderByDueAt(UUID courseId);
 @Lock(LockModeType.PESSIMISTIC_WRITE) @Query("select a from Assignment a where a.id=:id") Optional<Assignment> lockById(@Param("id") UUID id);
}
