package com.lms.enrollments;
import com.lms.common.*; import com.lms.common.AcademicEnums.*; import com.lms.courses.entity.Course; import com.lms.users.entity.*; import com.lms.users.repository.ProfileRepository;
import org.springframework.http.*; import org.springframework.stereotype.Service; import org.springframework.transaction.annotation.Transactional; import org.springframework.web.server.ResponseStatusException; import java.util.*;
import static com.lms.enrollments.EnrollmentDtos.View;
@Service public class EnrollmentService {
 private final EnrollmentRepository repo; private final ProfileRepository profiles; private final AcademicAccess access;
 public EnrollmentService(EnrollmentRepository r,ProfileRepository p,AcademicAccess a){repo=r;profiles=p;access=a;}
 @Transactional public View enroll(UUID courseId,UUID studentId){access.admin();Course c=access.course(courseId);Profile s=profiles.findById(studentId).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND,"No se encontró el estudiante."));if(s.getRole()!=Role.STUDENT)throw new ResponseStatusException(HttpStatus.BAD_REQUEST,"El perfil no corresponde a un estudiante.");Enrollment e=repo.findByCourse_IdAndStudent_Id(courseId,studentId).map(existing->{existing.setStatus(EnrollmentStatus.ACTIVE);return existing;}).orElseGet(()->new Enrollment(c,s));return view(repo.save(e));}
 @Transactional public void withdraw(UUID courseId,UUID studentId){access.admin();Enrollment e=repo.findByCourse_IdAndStudent_Id(courseId,studentId).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND,"No se encontró la matrícula."));e.setStatus(EnrollmentStatus.WITHDRAWN);}
 @Transactional(readOnly=true) public List<View> byCourse(UUID courseId){Course c=access.course(courseId);access.manageCourse(c);return repo.findByCourse_IdAndStatus(courseId,EnrollmentStatus.ACTIVE).stream().map(this::view).toList();}
 @Transactional(readOnly=true) public List<View> mine(){Profile p=access.actor();if(p.getRole()!=Role.STUDENT)throw new ResponseStatusException(HttpStatus.FORBIDDEN);return repo.findByStudent_IdAndStatus(p.getId(),EnrollmentStatus.ACTIVE).stream().map(this::view).toList();}
 private View view(Enrollment e){return new View(e.getId(),e.getCourse().getId(),e.getCourse().getName(),e.getStudent().getId(),e.getStudent().getEmail(),e.getStudent().getFirstName()+" "+e.getStudent().getLastName(),e.getStatus().name(),e.getEnrolledAt());}
}
