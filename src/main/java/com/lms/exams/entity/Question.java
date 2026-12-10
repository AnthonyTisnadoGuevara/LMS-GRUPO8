package com.lms.exams.entity;
import com.lms.common.*; import com.lms.common.AcademicEnums.QuestionType; import jakarta.persistence.*; import java.math.BigDecimal;
@Entity @Table(name="questions",uniqueConstraints=@UniqueConstraint(columnNames={"exam_id","position"}))
public class Question extends BaseEntity {
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="exam_id",nullable=false) private Exam exam;
 @Enumerated(EnumType.STRING) @Column(name="question_type",nullable=false,length=20) private QuestionType type;
 @Column(nullable=false,columnDefinition="text") private String prompt; @Column(nullable=false,precision=8,scale=2) private BigDecimal points; @Column(nullable=false) private int position;
 protected Question(){} public Question(Exam exam,QuestionType type,String prompt,BigDecimal points,int position){this.exam=exam;this.type=type;this.prompt=prompt;this.points=points;this.position=position;}
 public void update(QuestionType type,String prompt,BigDecimal points,int position){this.type=type;this.prompt=prompt;this.points=points;this.position=position;}
 public Exam getExam(){return exam;} public QuestionType getType(){return type;} public String getPrompt(){return prompt;} public BigDecimal getPoints(){return points;} public int getPosition(){return position;}
}
