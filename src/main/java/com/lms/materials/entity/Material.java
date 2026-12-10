package com.lms.materials.entity;
import com.lms.common.*; import com.lms.common.AcademicEnums.MaterialType; import com.lms.courses.entity.Course; import com.lms.modules.entity.*; import com.lms.users.entity.Profile;
import jakarta.persistence.*; import java.time.Instant;
@Entity @Table(name="materials")
public class Material extends BaseEntity {
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="course_id",nullable=false) private Course course;
 @ManyToOne(fetch=FetchType.LAZY) @JoinColumn(name="module_id") private LearningModule module;
 @ManyToOne(fetch=FetchType.LAZY) @JoinColumn(name="lesson_id") private Lesson lesson;
 @Column(nullable=false,length=200) private String title; @Column(columnDefinition="text") private String description;
 @Enumerated(EnumType.STRING) @Column(name="material_type",nullable=false,length=20) private MaterialType type;
 @Column(name="storage_bucket",length=100) private String storageBucket; @Column(name="storage_key",columnDefinition="text") private String storageKey;
 @Column(name="external_url",columnDefinition="text") private String externalUrl; @Column(name="mime_type",length=150) private String mimeType;
 @Column(name="size_bytes") private Long sizeBytes;
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="created_by",nullable=false) private Profile createdBy;
 @Column(name="deleted_at") private Instant deletedAt;
 protected Material(){}
 public Material(Course course,LearningModule module,Lesson lesson,String title,String description,String url,Profile author){this.course=course;this.module=module;this.lesson=lesson;this.title=title;this.description=description;this.externalUrl=url;this.type=MaterialType.LINK;this.createdBy=author;}
 public Course getCourse(){return course;} public LearningModule getModule(){return module;} public Lesson getLesson(){return lesson;} public String getTitle(){return title;} public String getDescription(){return description;} public String getExternalUrl(){return externalUrl;} public MaterialType getType(){return type;} public Instant getDeletedAt(){return deletedAt;} public void delete(){deletedAt=Instant.now();}
}
