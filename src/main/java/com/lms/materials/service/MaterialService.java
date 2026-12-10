package com.lms.materials.service;
import com.lms.common.*; import com.lms.courses.entity.Course; import com.lms.materials.dto.MaterialDtos.*; import com.lms.materials.entity.Material; import com.lms.materials.repository.MaterialRepository; import com.lms.modules.entity.*; import com.lms.modules.repository.LessonRepository;
import org.springframework.http.*; import org.springframework.stereotype.Service; import org.springframework.transaction.annotation.Transactional; import org.springframework.web.server.ResponseStatusException; import java.util.*;
@Service public class MaterialService {
 private final MaterialRepository materials; private final LessonRepository lessons; private final AcademicAccess access;
 public MaterialService(MaterialRepository m,LessonRepository l,AcademicAccess a){materials=m;lessons=l;access=a;}
 @Transactional public View create(UUID lessonId,Create r){Lesson lesson=lessons.findById(lessonId).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND,"No se encontró la lección."));Course c=lesson.getModule().getCourse();access.manageCourse(c);Material m=materials.save(new Material(c,lesson.getModule(),lesson,r.title(),r.description(),r.url(),access.actor()));return view(m);}
 @Transactional(readOnly=true) public List<View> list(UUID courseId){Course c=access.course(courseId);access.readCourse(c);boolean student=access.actor().getRole()==com.lms.users.entity.Role.STUDENT;return materials.findByCourse_IdAndDeletedAtIsNullOrderByCreatedAtDesc(courseId).stream().filter(m->!student||m.getLesson()!=null&&m.getLesson().isPublished()&&m.getModule().isPublished()).map(MaterialService::view).toList();}
 private static View view(Material m){return new View(m.getId(),m.getCourse().getId(),m.getModule()==null?null:m.getModule().getId(),m.getLesson()==null?null:m.getLesson().getId(),m.getTitle(),m.getDescription(),m.getExternalUrl());}
}
