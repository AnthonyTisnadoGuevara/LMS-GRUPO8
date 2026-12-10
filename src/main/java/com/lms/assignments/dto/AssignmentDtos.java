package com.lms.assignments.dto;
import jakarta.validation.constraints.*; import java.math.BigDecimal; import java.time.Instant; import java.util.UUID;
public final class AssignmentDtos {private AssignmentDtos(){}
 public record Create(@NotNull UUID courseId,UUID moduleId,@NotBlank @Size(max=200) String title,@Size(max=10000) String description,@Size(max=20000) String instructions,Instant dueAt,@NotNull @DecimalMin("0.01") BigDecimal maxScore,@Min(1) int maxAttempts,boolean allowLate){}
 public record Update(@NotBlank @Size(max=200) String title,@Size(max=10000) String description,@Size(max=20000) String instructions,Instant dueAt){}
 public record Submit(@Size(max=10000) String comments){}
 public record GradeRequest(@NotNull @DecimalMin("0.00") BigDecimal score,@Size(max=10000) String feedback){}
 public record View(UUID id,UUID courseId,String title,String description,String instructions,Instant publishedAt,Instant dueAt,BigDecimal maxScore,int maxAttempts,boolean allowLate,String status){}
 public record SubmissionView(UUID id,UUID assignmentId,UUID studentId,String studentName,int attemptNumber,Instant submittedAt,String comments,String status,BigDecimal score,String feedback){}
}
