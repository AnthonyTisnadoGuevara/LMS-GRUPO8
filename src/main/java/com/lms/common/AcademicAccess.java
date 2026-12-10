package com.lms.common;
import com.lms.courses.entity.Course; import com.lms.courses.repository.CourseRepository; import com.lms.enrollments.*; import com.lms.common.AcademicEnums.EnrollmentStatus; import com.lms.users.entity.*; import com.lms.users.repository.ProfileRepository;
import org.springframework.http.HttpStatus; import org.springframework.security.core.context.SecurityContextHolder; import org.springframework.stereotype.Component; import org.springframework.web.server.ResponseStatusException; import java.util.UUID;
@Component
public class AcademicAccess {
 private final ProfileRepository profiles; private final CourseRepository courses; private final EnrollmentRepository enrollments;
 public AcademicAccess(ProfileRepository p,CourseRepository c,EnrollmentRepository e){profiles=p;courses=c;enrollments=e;}
 public Profile actor(){String email=SecurityContextHolder.getContext().getAuthentication().getName();return profiles.findByEmailIgnoreCase(email).orElseThrow(()->new ResponseStatusException(HttpStatus.UNAUTHORIZED));}
 public Course course(UUID id){return courses.findById(id).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND,"No se encontró el curso."));}
 public void manageCourse(Course c){Profile p=actor();if(p.getRole()==Role.ADMIN)return;if(p.getRole()!=Role.TEACHER||!courses.existsByIdAndTeachers_Id(c.getId(),p.getId()))throw new ResponseStatusException(HttpStatus.FORBIDDEN,"No tiene autorización para acceder al curso.");}
 public void readCourse(Course c){Profile p=actor();if(p.getRole()==Role.ADMIN)return;if(p.getRole()==Role.TEACHER&&courses.existsByIdAndTeachers_Id(c.getId(),p.getId()))return;if(p.getRole()==Role.STUDENT&&enrollments.existsByCourse_IdAndStudent_IdAndStatus(c.getId(),p.getId(),EnrollmentStatus.ACTIVE))return;throw new ResponseStatusException(HttpStatus.FORBIDDEN,"No tiene autorización para acceder al curso.");}
 public void admin(){if(actor().getRole()!=Role.ADMIN)throw new ResponseStatusException(HttpStatus.FORBIDDEN,"Se requiere el rol de administrador.");}
 public void requireStudent(){if(actor().getRole()!=Role.STUDENT)throw new ResponseStatusException(HttpStatus.FORBIDDEN,"Se requiere el rol de estudiante.");}
 public void requireTeacherOrAdmin(Course c){manageCourse(c);}
 public void enrollment(UUID courseId){Profile p=actor();if(p.getRole()==Role.ADMIN||courses.existsByIdAndTeachers_Id(courseId,p.getId()))return;if(!enrollments.existsByCourse_IdAndStudent_IdAndStatus(courseId,p.getId(),EnrollmentStatus.ACTIVE))throw new ResponseStatusException(HttpStatus.FORBIDDEN,"Se requiere una matrícula activa en el curso.");}
}
