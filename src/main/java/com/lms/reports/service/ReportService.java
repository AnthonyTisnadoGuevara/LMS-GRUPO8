package com.lms.reports.service;

import com.lms.assignments.entity.*;
import com.lms.assignments.repository.*;
import com.lms.common.AcademicAccess;
import com.lms.common.AcademicEnums.*;
import com.lms.courses.entity.Course;
import com.lms.courses.repository.CourseRepository;
import com.lms.enrollments.*;
import com.lms.exams.entity.*;
import com.lms.exams.repository.*;
import com.lms.grades.entity.Grade;
import com.lms.grades.repository.GradeRepository;
import com.lms.reports.dto.ReportDtos.*;
import com.lms.users.entity.*;
import com.lms.users.repository.ProfileRepository;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;
import org.springframework.data.domain.*;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class ReportService {
    private final AcademicAccess access;
    private final ProfileRepository profiles;
    private final CourseRepository courses;
    private final EnrollmentRepository enrollments;
    private final AssignmentRepository assignments;
    private final SubmissionRepository submissions;
    private final ExamRepository exams;
    private final ExamAttemptRepository attempts;
    private final QuestionRepository questions;
    private final GradeRepository grades;

    public ReportService(AcademicAccess access,ProfileRepository profiles,CourseRepository courses,EnrollmentRepository enrollments,
                         AssignmentRepository assignments,SubmissionRepository submissions,ExamRepository exams,
                         ExamAttemptRepository attempts,QuestionRepository questions,GradeRepository grades) {
        this.access=access;this.profiles=profiles;this.courses=courses;this.enrollments=enrollments;
        this.assignments=assignments;this.submissions=submissions;this.exams=exams;this.attempts=attempts;this.questions=questions;this.grades=grades;
    }

    @Transactional(readOnly=true)
    public Bundle admin() {
        access.admin();
        return bundle(courses.findAll());
    }

    @Transactional(readOnly=true)
    public Bundle teacher() {
        if (access.actor().getRole()!=Role.TEACHER) throw new ResponseStatusException(HttpStatus.FORBIDDEN,"Se requiere el rol de docente.");
        return bundle(courses.findDistinctByTeachers_Id(access.actor().getId()));
    }

    @Transactional(readOnly=true)
    public Page<StudentProgress> teacherStudents(UUID courseId,Pageable pageable) {
        Course course=access.course(courseId);access.manageCourse(course);
        Pageable safe=PageRequest.of(Math.max(0,pageable.getPageNumber()),Math.min(100,Math.max(1,pageable.getPageSize())),org.springframework.data.domain.Sort.by("createdAt"));
        return enrollments.findByCourse_IdAndStatus(courseId,EnrollmentStatus.ACTIVE,safe).map(e->progress(e.getStudent(),course));
    }

    @Transactional(readOnly=true)
    public StudentReport mine() {
        Profile student=access.actor();
        if (student.getRole()!=Role.STUDENT) throw new ResponseStatusException(HttpStatus.FORBIDDEN,"Se requiere el rol de estudiante.");
        return studentReport(student);
    }

    @Transactional(readOnly=true)
    public Page<UserStudent> adminStudents(Pageable pageable) {
        access.admin();
        Pageable safe=PageRequest.of(Math.max(0,pageable.getPageNumber()),Math.min(100,Math.max(1,pageable.getPageSize())),org.springframework.data.domain.Sort.by("lastName"));
        return profiles.findAllByRole(Role.STUDENT,safe).map(p->new UserStudent(p.getId(),p.getFirstName()+" "+p.getLastName(),p.getEmail()));
    }

    @Transactional(readOnly=true)
    public StudentReport adminStudent(UUID id) {
        access.admin();
        Profile student=profiles.findById(id).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND,"No se encontró el estudiante."));
        if (student.getRole()!=Role.STUDENT) throw new ResponseStatusException(HttpStatus.BAD_REQUEST,"El perfil no corresponde a un estudiante.");
        return studentReport(student);
    }

    public record UserStudent(UUID id,String name,String email) {}

    private Bundle bundle(List<Course> rows) {
        List<CourseRow> courseRows=new ArrayList<>();List<AssignmentRow> assignmentRows=new ArrayList<>();List<ExamRow> examRows=new ArrayList<>();
        long taskCount=0,examCount=0,submissionCount=0,attemptCount=0,activeEnrollmentCount=0;
        for(Course course:rows) {
            List<Enrollment> active=enrollments.findByCourse_IdAndStatus(course.getId(),EnrollmentStatus.ACTIVE);
            List<Assignment> courseAssignments=assignments.findByCourse_IdOrderByDueAt(course.getId());
            List<Exam> courseExams=exams.findByCourse_IdOrderByOpensAt(course.getId());
            List<Grade> courseGrades=grades.findByCourse_IdOrderByCreatedAtDesc(course.getId());
            activeEnrollmentCount+=active.size();taskCount+=courseAssignments.size();examCount+=courseExams.size();
            for(Assignment assignment:courseAssignments) {
                long total=submissions.countByAssignment_Id(assignment.getId());submissionCount+=total;
                long studentsWithSubmission=submissions.countDistinctStudentsByAssignment(assignment.getId());
                long graded=submissions.countByAssignment_IdAndStatus(assignment.getId(),SubmissionStatus.GRADED);
                long late=submissions.countByAssignment_IdAndStatus(assignment.getId(),SubmissionStatus.LATE);
                List<Submission> delivered=submissions.findByAssignment_IdOrderBySubmittedAt(assignment.getId());
                BigDecimal avg=averagePercent(delivered.stream().filter(s->s.getScore()!=null).map(s->percent(s.getScore(),assignment.getMaxScore())).toList());
                assignmentRows.add(new AssignmentRow(assignment.getId(),assignment.getTitle(),course.getId(),course.getName(),assignment.getDueAt(),assignment.getStatus().name(),total,
                        assignment.getStatus()==AssignmentStatus.PUBLISHED?Math.max(0,active.size()-studentsWithSubmission):0,graded,late,avg));
            }
            for(Exam exam:courseExams) {
                long total=attempts.countByExam_Id(exam.getId());attemptCount+=total;
                long done=attempts.countByExam_IdAndStatus(exam.getId(),AttemptStatus.SUBMITTED)+attempts.countByExam_IdAndStatus(exam.getId(),AttemptStatus.GRADED)+attempts.countByExam_IdAndStatus(exam.getId(),AttemptStatus.EXPIRED);
                long manual=attempts.countPendingManualByExam(exam.getId(),QuestionType.ESSAY);
                BigDecimal max=examMax(exam);BigDecimal raw=attempts.averageScoreByExam(exam.getId(),AttemptStatus.GRADED);
                BigDecimal avg=raw==null?null:percent(raw,max);
                examRows.add(new ExamRow(exam.getId(),exam.getTitle(),course.getId(),course.getName(),exam.getClosesAt(),exam.getStatus().name(),attempts.countDistinctStudentsByExam(exam.getId()),done,manual,avg));
            }
            courseRows.add(new CourseRow(course.getId(),course.getName(),course.getCode(),course.getTeachers().stream().map(p->p.getFirstName()+" "+p.getLastName()).sorted().toList(),active.size(),courseAssignments.size(),courseExams.size(),averagePercent(courseGrades.stream().map(g->percent(g.getScore(),g.getMaxScore())).toList())));
        }
        long allUsers=profiles.count();
        Dashboard dashboard=new Dashboard(allUsers,profiles.countByRole(Role.STUDENT),profiles.countByRole(Role.TEACHER),rows.size(),activeEnrollmentCount,taskCount,examCount,submissionCount,attemptCount);
        return new Bundle(dashboard,courseRows,assignmentRows,examRows);
    }

    private StudentReport studentReport(Profile student) {
        List<StudentProgress> progress=enrollments.findByStudent_IdAndStatus(student.getId(),EnrollmentStatus.ACTIVE).stream()
                .map(e->progress(student,e.getCourse())).toList();
        List<GradeRow> gradeRows=grades.findByStudent_IdOrderByCreatedAtDesc(student.getId()).stream().map(g->new GradeRow(g.getId(),g.getTitle(),g.getSourceType().name(),g.getScore(),g.getMaxScore(),percent(g.getScore(),g.getMaxScore()),g.getFeedback(),g.getGradedAt(),g.getCourse().getName())).toList();
        return new StudentReport(student.getFirstName()+" "+student.getLastName(),progress,gradeRows);
    }

    private StudentProgress progress(Profile student,Course course) {
        List<Assignment> tasks=assignments.findByCourse_IdOrderByDueAt(course.getId()).stream().filter(a->a.getStatus()==AssignmentStatus.PUBLISHED).toList();
        List<Exam> examsForCourse=exams.findByCourse_IdOrderByOpensAt(course.getId()).stream().filter(e->e.getStatus()==ExamStatus.PUBLISHED).toList();
        long submitted=tasks.stream().filter(a->submissions.findFirstByAssignment_IdAndStudent_IdOrderByAttemptNumberDesc(a.getId(),student.getId()).isPresent()).count();
        long completed=examsForCourse.stream().filter(e->attempts.findByStudent_IdAndExam_Id(student.getId(),e.getId()).stream().anyMatch(a->a.getStatus()!=AttemptStatus.IN_PROGRESS)).count();
        List<Grade> studentGrades=grades.findByCourse_IdAndStudent_IdOrderByCreatedAtDesc(course.getId(),student.getId());
        long total=tasks.size()+examsForCourse.size(),done=submitted+completed;
        BigDecimal pct=total==0?BigDecimal.ZERO:BigDecimal.valueOf(done*100.0/total).setScale(1,RoundingMode.HALF_UP);
        return new StudentProgress(student.getId(),student.getFirstName()+" "+student.getLastName(),student.getEmail(),course.getId(),course.getName(),course.getCode(),tasks.size(),submitted,tasks.size()-submitted,examsForCourse.size(),completed,averagePercent(studentGrades.stream().map(g->percent(g.getScore(),g.getMaxScore())).toList()),pct);
    }

    private BigDecimal examMax(Exam exam) { return questions.findByExam_IdOrderByPosition(exam.getId()).stream().map(Question::getPoints).reduce(BigDecimal.ZERO,BigDecimal::add); }
    private static BigDecimal percent(BigDecimal score,BigDecimal max) {
        if(score==null||max==null||max.signum()<=0)return null;
        return score.multiply(BigDecimal.valueOf(100)).divide(max,1,RoundingMode.HALF_UP);
    }
    private static BigDecimal averagePercent(List<BigDecimal> values) {
        List<BigDecimal> actual=values.stream().filter(Objects::nonNull).toList();
        if(actual.isEmpty())return null;
        return actual.stream().reduce(BigDecimal.ZERO,BigDecimal::add).divide(BigDecimal.valueOf(actual.size()),1,RoundingMode.HALF_UP);
    }
}
