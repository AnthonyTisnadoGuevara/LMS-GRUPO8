package com.lms.exams.entity;
import com.lms.common.*; import jakarta.persistence.*; import java.math.BigDecimal; import java.time.Instant;
@Entity @Table(name="exam_answers",uniqueConstraints=@UniqueConstraint(columnNames={"attempt_id","question_id"}))
public class ExamAnswer extends BaseEntity {
 @Column(name="exam_id",nullable=false) private java.util.UUID examId;
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="attempt_id",nullable=false) private ExamAttempt attempt;
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="question_id",nullable=false) private Question question;
 @Column(name="answer_text",columnDefinition="text") private String answerText;
 @Column(name="is_correct") private Boolean correct; @Column(name="awarded_points",precision=8,scale=2) private BigDecimal awardedPoints; @Column(name="graded_at") private Instant gradedAt;
 protected ExamAnswer(){} public ExamAnswer(ExamAttempt a,Question q,String text){this.examId=a.getExam().getId();this.attempt=a;this.question=q;this.answerText=text;}
 public void updateAnswer(String text){this.answerText=text;this.correct=null;this.awardedPoints=null;this.gradedAt=null;}
 public void grade(boolean correct,BigDecimal points){this.correct=correct;this.awardedPoints=points;this.gradedAt=Instant.now();}
 public ExamAttempt getAttempt(){return attempt;} public Question getQuestion(){return question;} public String getAnswerText(){return answerText;} public Boolean getCorrect(){return correct;} public BigDecimal getAwardedPoints(){return awardedPoints;} public Instant getGradedAt(){return gradedAt;}
}
