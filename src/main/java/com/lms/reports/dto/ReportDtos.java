package com.lms.reports.dto;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

public final class ReportDtos {
    private ReportDtos() {}
    public record Dashboard(long users,long students,long teachers,long courses,long activeEnrollments,long assignments,long exams,long submissions,long examAttempts) {}
    public record CourseRow(UUID courseId,String name,String code,List<String> teachers,long students,long assignments,long exams,BigDecimal averagePercent) {}
    public record AssignmentRow(UUID id,String title,UUID courseId,String courseName,Instant dueAt,String status,long submissions,long pendingStudents,long graded,long late,BigDecimal averagePercent) {}
    public record ExamRow(UUID id,String title,UUID courseId,String courseName,Instant closesAt,String status,long attemptedStudents,long completedAttempts,long pendingManual,BigDecimal averagePercent) {}
    public record Bundle(Dashboard dashboard,List<CourseRow> courses,List<AssignmentRow> assignments,List<ExamRow> exams) {}
    public record GradeRow(UUID id,String title,String sourceType,BigDecimal score,BigDecimal maxScore,BigDecimal percent,String feedback,Instant gradedAt,String courseName) {}
    public record StudentProgress(UUID studentId,String studentName,String studentEmail,UUID courseId,String courseName,String courseCode,long publishedTasks,long submittedTasks,long pendingTasks,long publishedExams,long completedExams,BigDecimal averagePercent,BigDecimal progressPercent) {}
    public record StudentReport(String studentName,List<StudentProgress> courses,List<GradeRow> grades) {}
}
