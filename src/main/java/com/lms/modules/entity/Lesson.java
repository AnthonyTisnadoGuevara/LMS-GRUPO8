package com.lms.modules.entity;
import com.lms.common.*; import jakarta.persistence.*;
@Entity @Table(name="lessons",uniqueConstraints=@UniqueConstraint(columnNames={"module_id","position"}))
public class Lesson extends BaseEntity {
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="module_id",nullable=false) private LearningModule module;
 @Column(nullable=false,length=200) private String title; @Column(columnDefinition="text") private String content;
 @Column(nullable=false) private int position; @Column(nullable=false) private boolean published;
 protected Lesson(){} public Lesson(LearningModule module,String title,String content,int position,boolean published){this.module=module;this.title=title;this.content=content;this.position=position;this.published=published;}
 public void update(String title,String content,int position,boolean published){this.title=title;this.content=content;this.position=position;this.published=published;}
 public LearningModule getModule(){return module;} public String getTitle(){return title;} public String getContent(){return content;} public int getPosition(){return position;} public boolean isPublished(){return published;}
}
