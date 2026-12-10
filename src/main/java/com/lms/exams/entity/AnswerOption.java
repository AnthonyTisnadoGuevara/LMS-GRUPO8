package com.lms.exams.entity;
import com.lms.common.*; import jakarta.persistence.*;
@Entity @Table(name="answer_options",uniqueConstraints=@UniqueConstraint(columnNames={"question_id","position"}))
public class AnswerOption extends BaseEntity {
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="question_id",nullable=false) private Question question;
 @Column(name="option_text",nullable=false,columnDefinition="text") private String text; @Column(name="is_correct",nullable=false) private boolean correct; @Column(nullable=false) private int position;
 protected AnswerOption(){} public AnswerOption(Question question,String text,boolean correct,int position){this.question=question;this.text=text;this.correct=correct;this.position=position;}
 public Question getQuestion(){return question;} public String getText(){return text;} public boolean isCorrect(){return correct;} public int getPosition(){return position;}
}
