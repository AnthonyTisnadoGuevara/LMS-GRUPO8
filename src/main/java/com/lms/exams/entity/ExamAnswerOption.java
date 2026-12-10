package com.lms.exams.entity;
import com.lms.common.BaseEntity; import jakarta.persistence.*; import java.util.UUID;
@Entity @Table(name="exam_answer_options")
public class ExamAnswerOption {
 @EmbeddedId private ExamAnswerOptionId id;
 @MapsId("examAnswerId") @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="exam_answer_id") private ExamAnswer answer;
 @MapsId("answerOptionId") @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="answer_option_id") private AnswerOption option;
 @Column(name="question_id",nullable=false) private UUID questionId;
 @Column(name="created_at",nullable=false,updatable=false) private java.time.Instant createdAt;
 protected ExamAnswerOption(){} public ExamAnswerOption(ExamAnswer answer,AnswerOption option){this.id=new ExamAnswerOptionId(answer.getId(),option.getId());this.answer=answer;this.option=option;this.questionId=option.getQuestion().getId();this.createdAt=java.time.Instant.now();}
 public ExamAnswer getAnswer(){return answer;} public AnswerOption getOption(){return option;}
}
