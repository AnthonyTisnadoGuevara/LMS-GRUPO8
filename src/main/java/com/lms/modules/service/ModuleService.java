package com.lms.modules.service;
import com.lms.common.*; import com.lms.courses.entity.Course; import com.lms.modules.dto.ModuleDtos.*; import com.lms.modules.entity.*; import com.lms.modules.repository.*;
import org.springframework.http.*; import org.springframework.stereotype.Service; import org.springframework.transaction.annotation.Transactional; import org.springframework.web.server.ResponseStatusException; import java.util.*;
@Service public class ModuleService {
 private final LearningModuleRepository modules; private final LessonRepository lessons; private final AcademicAccess access;
 public ModuleService(LearningModuleRepository m,LessonRepository l,AcademicAccess a){modules=m;lessons=l;access=a;}
 @Transactional public View create(UUID courseId,Write r){Course c=access.course(courseId);access.manageCourse(c);return view(modules.save(new LearningModule(c,r.title(),r.description(),r.position(),r.published())));}
 @Transactional(readOnly=true) public List<View> list(UUID courseId){Course c=access.course(courseId);access.readCourse(c);boolean student=access.actor().getRole()==com.lms.users.entity.Role.STUDENT;return modules.findByCourse_IdOrderByPosition(courseId).stream().filter(m->!student||m.isPublished()).map(m->view(m,student)).toList();}
 @Transactional public View update(UUID id,Write r){LearningModule m=module(id);access.manageCourse(m.getCourse());m.update(r.title(),r.description(),r.position(),r.published());return view(m);}
 @Transactional public void delete(UUID id){LearningModule m=module(id);access.manageCourse(m.getCourse());modules.delete(m);}
 @Transactional public LessonView createLesson(UUID moduleId,LessonWrite r){LearningModule m=module(moduleId);access.manageCourse(m.getCourse());return lessonView(lessons.save(new Lesson(m,r.title(),r.content(),r.position(),r.published())));}
 @Transactional public LessonView updateLesson(UUID lessonId,LessonWrite r){Lesson l=lesson(lessonId);access.manageCourse(l.getModule().getCourse());l.update(r.title(),r.content(),r.position(),r.published());return lessonView(l);}
 @Transactional public void deleteLesson(UUID lessonId){Lesson l=lesson(lessonId);access.manageCourse(l.getModule().getCourse());lessons.delete(l);}
 @Transactional(readOnly=true) public List<LessonView> listLessons(UUID moduleId){LearningModule m=module(moduleId);access.readCourse(m.getCourse());boolean student=access.actor().getRole()==com.lms.users.entity.Role.STUDENT;if(student&&!m.isPublished())throw new ResponseStatusException(HttpStatus.NOT_FOUND,"No se encontró el módulo.");return lessons.findByModule_IdOrderByPosition(moduleId).stream().filter(l->!student||l.isPublished()).map(ModuleService::lessonView).toList();}
 private LearningModule module(UUID id){return modules.findById(id).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND,"No se encontró el módulo."));}
 private Lesson lesson(UUID id){return lessons.findById(id).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND,"No se encontró la lección."));}
 private View view(LearningModule m){return view(m,false);} private View view(LearningModule m,boolean student){List<LessonView> ls=lessons.findByModule_IdOrderByPosition(m.getId()).stream().filter(l->!student||l.isPublished()).map(ModuleService::lessonView).toList();return new View(m.getId(),m.getCourse().getId(),m.getTitle(),m.getDescription(),m.getPosition(),m.isPublished(),ls);}
 private static LessonView lessonView(Lesson l){return new LessonView(l.getId(),l.getTitle(),l.getContent(),l.getPosition(),l.isPublished());}
}
