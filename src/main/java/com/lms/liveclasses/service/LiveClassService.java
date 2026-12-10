package com.lms.liveclasses.service;
import com.lms.common.*; import com.lms.courses.entity.Course; import com.lms.liveclasses.dto.LiveClassDtos.*; import com.lms.liveclasses.entity.LiveClass; import com.lms.liveclasses.repository.LiveClassRepository;
import org.springframework.stereotype.Service; import org.springframework.transaction.annotation.Transactional; import java.util.*;
@Service public class LiveClassService {
 private final LiveClassRepository repo; private final AcademicAccess access;
 public LiveClassService(LiveClassRepository r,AcademicAccess a){repo=r;access=a;}
 @Transactional public View create(Create r){Course c=access.course(r.courseId());access.manageCourse(c);LiveClass live=repo.save(new LiveClass(c,access.actor(),r.title(),r.description(),r.startsAt(),r.durationMinutes(),r.accessUrl()));return view(live);}
 @Transactional(readOnly=true) public List<View> list(UUID courseId){Course c=access.course(courseId);access.readCourse(c);return repo.findByCourse_IdOrderByStartsAt(courseId).stream().map(LiveClassService::view).toList();}
 private static View view(LiveClass l){return new View(l.getId(),l.getCourse().getId(),l.getTitle(),l.getDescription(),l.getStartsAt(),l.getDurationMinutes(),l.getAccessUrl(),l.getStatus().name());}
}
