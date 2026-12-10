package com.lms.exams.entity;
import com.lms.common.*; import com.lms.common.AcademicEnums.ExamStatus; import com.lms.courses.entity.Course; import com.lms.modules.entity.LearningModule; import com.lms.users.entity.Profile;
import jakarta.persistence.*; import java.time.Instant;
@Entity @Table(name="exams")
public class Exam extends BaseEntity {
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="course_id",nullable=false) private Course course;
 @ManyToOne(fetch=FetchType.LAZY) @JoinColumn(name="module_id") private LearningModule module;
 @Column(nullable=false,length=200) private String title; @Column(columnDefinition="text") private String description;
 @Column(name="opens_at") private Instant opensAt; @Column(name="closes_at") private Instant closesAt;
 @Column(name="duration_minutes",nullable=false) private int durationMinutes; @Column(name="max_attempts",nullable=false) private int maxAttempts;
 @Column(name="randomize_questions",nullable=false) private boolean randomizeQuestions;
 @Enumerated(EnumType.STRING) @Column(nullable=false,length=20) private ExamStatus status=ExamStatus.DRAFT;
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="created_by",nullable=false) private Profile createdBy;
 protected Exam(){}
 public Exam(Course c,LearningModule m,String title,String description,Instant opens,Instant closes,int duration,int maxAttempts,boolean randomize,Profile author){this.course=c;this.module=m;this.title=title;this.description=description;this.opensAt=opens;this.closesAt=closes;this.durationMinutes=duration;this.maxAttempts=maxAttempts;this.randomizeQuestions=randomize;this.createdBy=author;}
 public void publish(){status=ExamStatus.PUBLISHED;}
 public void update(String title,String description,Instant opensAt,Instant closesAt,int durationMinutes,int maxAttempts,boolean randomizeQuestions){this.title=title;this.description=description;this.opensAt=opensAt;this.closesAt=closesAt;this.durationMinutes=durationMinutes;this.maxAttempts=maxAttempts;this.randomizeQuestions=randomizeQuestions;}
 public void close(){status=ExamStatus.CLOSED;}
 public Course getCourse(){return course;} public LearningModule getModule(){return module;} public String getTitle(){return title;} public String getDescription(){return description;} public Instant getOpensAt(){return opensAt;} public Instant getClosesAt(){return closesAt;} public int getDurationMinutes(){return durationMinutes;} public int getMaxAttempts(){return maxAttempts;} public boolean isRandomizeQuestions(){return randomizeQuestions;} public ExamStatus getStatus(){return status;}
}
