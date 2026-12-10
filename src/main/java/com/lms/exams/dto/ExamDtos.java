package com.lms.exams.dto;
import com.lms.common.AcademicEnums.QuestionType; import jakarta.validation.Valid; import jakarta.validation.constraints.*; import java.math.BigDecimal; import java.time.Instant; import java.util.*;
public final class ExamDtos {private ExamDtos(){}
 public record Create(@NotNull UUID courseId,UUID moduleId,@NotBlank @Size(max=200) String title,@Size(max=10000) String description,Instant opensAt,Instant closesAt,@Min(1) int durationMinutes,@Min(1) int maxAttempts,boolean randomizeQuestions){}
 public record Update(@NotBlank @Size(max=200) String title,@Size(max=10000) String description,Instant opensAt,Instant closesAt,@Min(1) int durationMinutes,@Min(1) int maxAttempts,boolean randomizeQuestions){}
 public record OptionCreate(@NotBlank @Size(max=2000) String text,boolean correct,@Min(0) int position){}
 public record QuestionCreate(@NotNull QuestionType type,@NotBlank @Size(max=10000) String prompt,@NotNull @DecimalMin("0.01") BigDecimal points,@Min(0) int position,@Valid List<OptionCreate> options){}
 public record OptionView(UUID id,String text,int position){}
 public record QuestionView(UUID id,QuestionType type,String prompt,BigDecimal points,int position,List<OptionView> options){}
 public record SolutionOption(UUID id,String text,boolean correct,int position){}
 public record SolutionView(UUID id,QuestionType type,String prompt,BigDecimal points,int position,List<SolutionOption> options){}
 public record ExamView(UUID id,UUID courseId,String title,String description,Instant opensAt,Instant closesAt,int durationMinutes,int maxAttempts,boolean randomizeQuestions,String status){}
 public record Answer(@NotNull UUID questionId,List<UUID> optionIds,String text){}
 public record Submit(@NotNull List<@Valid Answer> answers){}
 public record SaveAnswer(@Size(max=10000) String text,List<UUID> optionIds){}
 public record QuestionAnswerView(UUID id,QuestionType type,String prompt,BigDecimal points,int position,List<OptionView> options,String answerText,List<UUID> selectedOptionIds){}
 public record ActiveAttemptView(UUID id,UUID examId,int attemptNumber,Instant startedAt,Instant deadlineAt,String status,List<QuestionAnswerView> questions){}
 public record AnswerSavedView(boolean saved,String status,Instant deadlineAt){}
 public record ReviewAnswerView(UUID questionId,QuestionType type,String prompt,BigDecimal maxPoints,String answerText,List<OptionView> selectedOptions,BigDecimal awardedPoints,boolean pendingManual){}
 public record AttemptReviewView(UUID id,UUID examId,int attemptNumber,UUID studentId,String studentName,String status,Instant startedAt,Instant deadlineAt,Instant submittedAt,BigDecimal score,boolean pendingManual,List<ReviewAnswerView> answers){}
 public record ManualGradeRequest(@NotNull Map<@NotNull UUID,@NotNull @DecimalMin("0.00") BigDecimal> scores,@Size(max=10000) String feedback){}
 public record AttemptView(UUID id,UUID examId,int attemptNumber,Instant startedAt,Instant deadlineAt,Instant submittedAt,String status,BigDecimal score,List<QuestionView> questions){}
 public record ManualGrade(@NotNull @DecimalMin("0.00") BigDecimal score){}
}
