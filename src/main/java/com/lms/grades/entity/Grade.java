package com.lms.grades.entity;
import com.lms.common.*; import com.lms.common.AcademicEnums.GradeSource; import com.lms.assignments.entity.Submission; import com.lms.courses.entity.Course; import com.lms.exams.entity.ExamAttempt; import com.lms.users.entity.Profile;
import jakarta.persistence.*; import java.math.BigDecimal; import java.time.Instant;
@Entity @Table(name="grades",indexes=@Index(name="idx_grades_student_course",columnList="student_id,course_id"))
public class Grade extends BaseEntity {
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="course_id",nullable=false) private Course course;
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="student_id",nullable=false) private Profile student;
 @Enumerated(EnumType.STRING) @Column(name="source_type",nullable=false,length=20) private GradeSource sourceType;
 @ManyToOne(fetch=FetchType.LAZY) @JoinColumn(name="submission_id") private Submission submission;
 @ManyToOne(fetch=FetchType.LAZY) @JoinColumn(name="exam_attempt_id") private ExamAttempt examAttempt;
 @Column(nullable=false,length=200) private String title; @Column(nullable=false,precision=8,scale=2) private BigDecimal score; @Column(name="max_score",nullable=false,precision=8,scale=2) private BigDecimal maxScore;
 @Column(columnDefinition="text") private String feedback; @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="graded_by",nullable=false) private Profile gradedBy;
 @Column(name="graded_at",nullable=false) private Instant gradedAt;
 protected Grade(){} public Grade(Course c,Profile s,GradeSource source,Submission submission,ExamAttempt attempt,String title,BigDecimal score,BigDecimal max,String feedback,Profile grader){this.course=c;this.student=s;this.sourceType=source;this.submission=submission;this.examAttempt=attempt;this.title=title;this.score=score;this.maxScore=max;this.feedback=feedback;this.gradedBy=grader;this.gradedAt=Instant.now();}
 public Course getCourse(){return course;} public Profile getStudent(){return student;} public GradeSource getSourceType(){return sourceType;} public Submission getSubmission(){return submission;} public ExamAttempt getExamAttempt(){return examAttempt;} public String getTitle(){return title;} public BigDecimal getScore(){return score;} public BigDecimal getMaxScore(){return maxScore;} public String getFeedback(){return feedback;} public Instant getGradedAt(){return gradedAt;}
}
