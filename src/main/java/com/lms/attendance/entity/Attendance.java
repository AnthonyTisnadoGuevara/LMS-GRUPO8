package com.lms.attendance.entity;
import com.lms.common.*; import com.lms.common.AcademicEnums.AttendanceStatus; import com.lms.liveclasses.entity.LiveClass; import com.lms.users.entity.Profile;
import jakarta.persistence.*; import java.time.Instant;
@Entity @Table(name="attendance",uniqueConstraints=@UniqueConstraint(columnNames={"live_class_id","student_id"}))
public class Attendance extends BaseEntity {
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="live_class_id",nullable=false) private LiveClass liveClass;
 @ManyToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="student_id",nullable=false) private Profile student;
 @Enumerated(EnumType.STRING) @Column(nullable=false,length=20) private AttendanceStatus status;
 @Column(name="joined_at") private Instant joinedAt; @Column(name="left_at") private Instant leftAt;
 @ManyToOne(fetch=FetchType.LAZY) @JoinColumn(name="marked_by") private Profile markedBy;
 protected Attendance(){} public Attendance(LiveClass liveClass,Profile student,AttendanceStatus status,Profile teacher){this.liveClass=liveClass;this.student=student;this.status=status;this.markedBy=teacher;}
 public void update(AttendanceStatus status,Profile teacher){this.status=status;this.markedBy=teacher;}
 public LiveClass getLiveClass(){return liveClass;} public Profile getStudent(){return student;} public AttendanceStatus getStatus(){return status;} public Instant getJoinedAt(){return joinedAt;} public Instant getLeftAt(){return leftAt;}
}
