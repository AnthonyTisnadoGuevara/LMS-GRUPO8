package com.lms.exams.entity;
import jakarta.persistence.*; import java.io.Serializable; import java.util.Objects; import java.util.UUID;
@Embeddable public class ExamAnswerOptionId implements Serializable {
 @Column(name="exam_answer_id") private UUID examAnswerId; @Column(name="answer_option_id") private UUID answerOptionId;
 public ExamAnswerOptionId(){} public ExamAnswerOptionId(UUID answerId,UUID optionId){examAnswerId=answerId;answerOptionId=optionId;}
 @Override public boolean equals(Object o){if(this==o)return true;if(!(o instanceof ExamAnswerOptionId x))return false;return Objects.equals(examAnswerId,x.examAnswerId)&&Objects.equals(answerOptionId,x.answerOptionId);}
 @Override public int hashCode(){return Objects.hash(examAnswerId,answerOptionId);}
}
