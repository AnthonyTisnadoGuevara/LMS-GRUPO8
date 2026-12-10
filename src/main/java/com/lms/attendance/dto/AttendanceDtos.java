package com.lms.attendance.dto;
import com.lms.common.AcademicEnums.AttendanceStatus; import jakarta.validation.constraints.*; import java.time.Instant; import java.util.UUID;
public final class AttendanceDtos {private AttendanceDtos(){} public record Mark(@NotNull UUID studentId,@NotNull AttendanceStatus status){} public record View(UUID id,UUID liveClassId,UUID courseId,UUID studentId,String studentName,AttendanceStatus status,Instant joinedAt,Instant leftAt){} }
