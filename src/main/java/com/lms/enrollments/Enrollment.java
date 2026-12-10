package com.lms.enrollments;
import com.lms.common.*; import com.lms.common.AcademicEnums.EnrollmentStatus; import com.lms.courses.entity.Course; import com.lms.users.entity.Profile;
import jakarta.persistence.*; import java.time.Instant;
@Entity @Table(name="enrollments",uniqueConstraints=@UniqueConstraint(columnNames={"course_id","student_id"}),indexes=@Index(name="idx_enrollments_student_status",columnList="student_id,status"))
public class Enrollment extends BaseEntity {
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="course_id",nullable=false) private Course course;
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="student_id",nullable=false) private Profile student;
 @Enumerated(EnumType.STRING) @Column(nullable=false,length=20) private EnrollmentStatus status=EnrollmentStatus.ACTIVE;
 @Column(name="enrolled_at",nullable=false,updatable=false) private Instant enrolledAt;
 protected Enrollment(){} public Enrollment(Course course,Profile student){this.course=course;this.student=student;this.status=EnrollmentStatus.ACTIVE;this.enrolledAt=Instant.now();}
 public Course getCourse(){return course;} public Profile getStudent(){return student;} public EnrollmentStatus getStatus(){return status;} public Instant getEnrolledAt(){return enrolledAt;} public void setStatus(EnrollmentStatus status){this.status=status;}
}
