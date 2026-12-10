package com.lms.enrollments;
import jakarta.validation.constraints.NotNull; import java.time.Instant; import java.util.UUID;
public final class EnrollmentDtos {private EnrollmentDtos(){} public record Create(@NotNull UUID studentId){} public record View(UUID id,UUID courseId,String courseName,UUID studentId,String studentEmail,String studentName,String status,Instant enrolledAt){} }
