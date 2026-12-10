package com.lms.assignments.entity;
import com.lms.common.*; import com.lms.common.AcademicEnums.SubmissionStatus; import com.lms.users.entity.Profile;
import jakarta.persistence.*; import java.math.BigDecimal; import java.time.Instant;
@Entity @Table(name="submissions",uniqueConstraints=@UniqueConstraint(columnNames={"assignment_id","student_id","attempt_number"}))
public class Submission extends BaseEntity {
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="assignment_id",nullable=false) private Assignment assignment;
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="student_id",nullable=false) private Profile student;
 @Column(name="attempt_number",nullable=false) private int attemptNumber; @Column(name="submitted_at",nullable=false) private Instant submittedAt;
 @Column(columnDefinition="text") private String comments;
 @Enumerated(EnumType.STRING) @Column(nullable=false,length=20) private SubmissionStatus status;
 @Column(precision=8,scale=2) private BigDecimal score; @Column(columnDefinition="text") private String feedback;
 protected Submission(){}
 public Submission(Assignment assignment,Profile student,int attemptNumber,String comments,SubmissionStatus status){this.assignment=assignment;this.student=student;this.attemptNumber=attemptNumber;this.comments=comments;this.status=status;this.submittedAt=Instant.now();}
 public void grade(BigDecimal score,String feedback){this.score=score;this.feedback=feedback;this.status=SubmissionStatus.GRADED;}
 public Assignment getAssignment(){return assignment;} public Profile getStudent(){return student;} public int getAttemptNumber(){return attemptNumber;} public Instant getSubmittedAt(){return submittedAt;} public String getComments(){return comments;} public SubmissionStatus getStatus(){return status;} public BigDecimal getScore(){return score;} public String getFeedback(){return feedback;}
}
