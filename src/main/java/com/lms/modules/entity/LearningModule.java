package com.lms.modules.entity;
import com.lms.common.*; import com.lms.courses.entity.Course; import jakarta.persistence.*;
@Entity @Table(name="modules",uniqueConstraints=@UniqueConstraint(columnNames={"course_id","position"}))
public class LearningModule extends BaseEntity {
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="course_id",nullable=false) private Course course;
 @Column(nullable=false,length=200) private String title; @Column(columnDefinition="text") private String description;
 @Column(nullable=false) private int position; @Column(nullable=false) private boolean published;
 protected LearningModule(){} public LearningModule(Course course,String title,String description,int position,boolean published){this.course=course;this.title=title;this.description=description;this.position=position;this.published=published;}
 public void update(String title,String description,int position,boolean published){this.title=title;this.description=description;this.position=position;this.published=published;}
 public Course getCourse(){return course;} public String getTitle(){return title;} public String getDescription(){return description;} public int getPosition(){return position;} public boolean isPublished(){return published;}
}
