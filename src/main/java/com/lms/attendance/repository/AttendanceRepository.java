package com.lms.attendance.repository;
import com.lms.attendance.entity.Attendance; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface AttendanceRepository extends JpaRepository<Attendance,UUID> {
 List<Attendance> findByStudent_IdOrderByCreatedAtDesc(UUID studentId);
 List<Attendance> findByLiveClass_Course_IdAndStudent_Id(UUID courseId,UUID studentId);
 Optional<Attendance> findByLiveClass_IdAndStudent_Id(UUID liveClassId,UUID studentId);
}
