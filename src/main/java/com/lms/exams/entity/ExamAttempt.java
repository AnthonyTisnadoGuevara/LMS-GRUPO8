package com.lms.exams.entity;
import com.lms.common.*; import com.lms.common.AcademicEnums.AttemptStatus; import com.lms.users.entity.Profile;
import jakarta.persistence.*; import java.math.BigDecimal; import java.time.Instant;
@Entity @Table(name="exam_attempts",uniqueConstraints=@UniqueConstraint(columnNames={"exam_id","student_id","attempt_number"}))
public class ExamAttempt extends BaseEntity {
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="exam_id",nullable=false) private Exam exam;
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="student_id",nullable=false) private Profile student;
 @Column(name="attempt_number",nullable=false) private int attemptNumber; @Column(name="started_at",nullable=false) private Instant startedAt;
 @Column(name="deadline_at",nullable=false) private Instant deadlineAt; @Column(name="submitted_at") private Instant submittedAt;
 @Enumerated(EnumType.STRING) @Column(nullable=false,length=20) private AttemptStatus status=AttemptStatus.IN_PROGRESS;
 @Column(precision=8,scale=2) private BigDecimal score;
 protected ExamAttempt(){}
 public ExamAttempt(Exam exam,Profile student,int number,Instant started,Instant deadline){this.exam=exam;this.student=student;this.attemptNumber=number;this.startedAt=started;this.deadlineAt=deadline;}
 public void finish(BigDecimal score,boolean requiresManual){this.submittedAt=Instant.now();this.score=score;this.status=requiresManual?AttemptStatus.SUBMITTED:AttemptStatus.GRADED;}
 public void grade(BigDecimal score){this.score=score;this.status=AttemptStatus.GRADED;}
 public void expire(BigDecimal score){this.score=score;this.status=AttemptStatus.EXPIRED;this.submittedAt=Instant.now();}
 public Exam getExam(){return exam;} public Profile getStudent(){return student;} public int getAttemptNumber(){return attemptNumber;} public Instant getStartedAt(){return startedAt;} public Instant getDeadlineAt(){return deadlineAt;} public Instant getSubmittedAt(){return submittedAt;} public AttemptStatus getStatus(){return status;} public BigDecimal getScore(){return score;}
}
