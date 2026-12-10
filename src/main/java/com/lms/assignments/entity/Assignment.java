package com.lms.assignments.entity;
import com.lms.common.*; import com.lms.common.AcademicEnums.AssignmentStatus; import com.lms.courses.entity.Course; import com.lms.modules.entity.LearningModule; import com.lms.users.entity.Profile;
import jakarta.persistence.*; import java.math.BigDecimal; import java.time.Instant;
@Entity @Table(name="assignments")
public class Assignment extends BaseEntity {
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="course_id",nullable=false) private Course course;
 @ManyToOne(fetch=FetchType.LAZY) @JoinColumn(name="module_id") private LearningModule module;
 @Column(nullable=false,length=200) private String title; @Column(columnDefinition="text") private String description; @Column(columnDefinition="text") private String instructions;
 @Column(name="published_at") private Instant publishedAt; @Column(name="due_at") private Instant dueAt;
 @Column(name="max_score",nullable=false,precision=8,scale=2) private BigDecimal maxScore;
 @Column(name="max_attempts",nullable=false) private int maxAttempts=1; @Column(name="allow_late",nullable=false) private boolean allowLate;
 @Enumerated(EnumType.STRING) @Column(nullable=false,length=20) private AssignmentStatus status=AssignmentStatus.DRAFT;
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="created_by",nullable=false) private Profile createdBy;
 protected Assignment(){}
 public Assignment(Course c,LearningModule m,String title,String description,String instructions,Instant due,BigDecimal maxScore,int maxAttempts,boolean allowLate,Profile author){this.course=c;this.module=m;this.title=title;this.description=description;this.instructions=instructions;this.dueAt=due;this.maxScore=maxScore;this.maxAttempts=maxAttempts;this.allowLate=allowLate;this.createdBy=author;}
 public Course getCourse(){return course;} public LearningModule getModule(){return module;} public String getTitle(){return title;} public String getDescription(){return description;} public String getInstructions(){return instructions;} public Instant getPublishedAt(){return publishedAt;} public Instant getDueAt(){return dueAt;} public BigDecimal getMaxScore(){return maxScore;} public int getMaxAttempts(){return maxAttempts;} public boolean isAllowLate(){return allowLate;} public AssignmentStatus getStatus(){return status;} public void publish(){status=AssignmentStatus.PUBLISHED;publishedAt=Instant.now();}
 public void update(String title,String description,String instructions,Instant dueAt){this.title=title;this.description=description;this.instructions=instructions;this.dueAt=dueAt;}
 public void close(){this.status=AssignmentStatus.CLOSED;}
}
