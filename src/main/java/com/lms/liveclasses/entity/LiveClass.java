package com.lms.liveclasses.entity;
import com.lms.common.*; import com.lms.common.AcademicEnums.LiveClassStatus; import com.lms.courses.entity.Course; import com.lms.users.entity.Profile;
import jakarta.persistence.*; import java.time.Instant;
@Entity @Table(name="live_classes")
public class LiveClass extends BaseEntity {
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="course_id",nullable=false) private Course course;
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="teacher_id",nullable=false) private Profile teacher;
 @Column(nullable=false,length=200) private String title; @Column(columnDefinition="text") private String description;
 @Column(name="starts_at",nullable=false) private Instant startsAt; @Column(name="duration_minutes",nullable=false) private int durationMinutes; @Column(name="access_url",nullable=false,columnDefinition="text") private String accessUrl;
 @Enumerated(EnumType.STRING) @Column(nullable=false,length=20) private LiveClassStatus status=LiveClassStatus.SCHEDULED;
 protected LiveClass(){} public LiveClass(Course c,Profile t,String title,String description,Instant starts,int duration,String url){course=c;teacher=t;this.title=title;this.description=description;startsAt=starts;durationMinutes=duration;accessUrl=url;}
 public Course getCourse(){return course;} public Profile getTeacher(){return teacher;} public String getTitle(){return title;} public String getDescription(){return description;} public Instant getStartsAt(){return startsAt;} public int getDurationMinutes(){return durationMinutes;} public String getAccessUrl(){return accessUrl;} public LiveClassStatus getStatus(){return status;}
}
