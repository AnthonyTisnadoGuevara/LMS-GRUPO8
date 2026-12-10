package com.lms.courses.entity;
import com.lms.common.*; import com.lms.common.AcademicEnums.CourseStatus; import com.lms.users.entity.Profile;
import jakarta.persistence.*; import java.time.Instant; import java.util.*;
@Entity @Table(name="courses")
public class Course extends BaseEntity {
 @Column(nullable=false,length=200) private String name;
 @Column(nullable=false,unique=true,length=40) private String code;
 @Column(columnDefinition="text") private String description;
 @Column(name="image_url",columnDefinition="text") private String imageUrl;
 @Column(name="starts_at") private Instant startsAt; @Column(name="ends_at") private Instant endsAt;
 @Enumerated(EnumType.STRING) @Column(nullable=false,length=20) private CourseStatus status=CourseStatus.DRAFT;
 @ManyToMany(fetch=FetchType.LAZY) @JoinTable(name="course_teachers",joinColumns=@JoinColumn(name="course_id"),inverseJoinColumns=@JoinColumn(name="teacher_id")) private Set<Profile> teachers=new HashSet<>();
 protected Course(){}
 public Course(String name,String code,String description,String imageUrl,Instant startsAt,Instant endsAt){this.name=name;this.code=code;this.description=description;this.imageUrl=imageUrl;this.startsAt=startsAt;this.endsAt=endsAt;}
 public void update(String name,String code,String description,String imageUrl,Instant startsAt,Instant endsAt,CourseStatus status){this.name=name;this.code=code;this.description=description;this.imageUrl=imageUrl;this.startsAt=startsAt;this.endsAt=endsAt;this.status=status;}
 public void assign(Profile teacher){teachers.add(teacher);} public void unassign(Profile teacher){teachers.remove(teacher);}
 public String getName(){return name;} public String getCode(){return code;} public String getDescription(){return description;} public String getImageUrl(){return imageUrl;} public Instant getStartsAt(){return startsAt;} public Instant getEndsAt(){return endsAt;} public CourseStatus getStatus(){return status;} public Set<Profile> getTeachers(){return teachers;}
}
