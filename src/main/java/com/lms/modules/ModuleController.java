package com.lms.modules;
import com.lms.modules.dto.ModuleDtos.*; import com.lms.modules.service.ModuleService; import jakarta.validation.Valid; import org.springframework.http.*; import org.springframework.security.access.prepost.PreAuthorize; import org.springframework.web.bind.annotation.*; import java.util.*;
@RestController @io.swagger.v3.oas.annotations.security.SecurityRequirement(name="bearerAuth") @RequestMapping("/api/v1") public class ModuleController {
 private final ModuleService service; public ModuleController(ModuleService s){service=s;}
 @PostMapping("/courses/{courseId}/modules") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public ResponseEntity<View> create(@PathVariable UUID courseId,@Valid @RequestBody Write r){return ResponseEntity.status(HttpStatus.CREATED).body(service.create(courseId,r));}
 @GetMapping("/courses/{courseId}/modules") public List<View> list(@PathVariable UUID courseId){return service.list(courseId);}
 @PutMapping("/modules/{id}") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public View update(@PathVariable UUID id,@Valid @RequestBody Write r){return service.update(id,r);}
 @DeleteMapping("/modules/{id}") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public ResponseEntity<Void> delete(@PathVariable UUID id){service.delete(id);return ResponseEntity.noContent().build();}
 @PostMapping("/modules/{id}/lessons") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public ResponseEntity<LessonView> createLesson(@PathVariable UUID id,@Valid @RequestBody LessonWrite r){return ResponseEntity.status(HttpStatus.CREATED).body(service.createLesson(id,r));}
 @GetMapping("/modules/{id}/lessons") public List<LessonView> listLessons(@PathVariable UUID id){return service.listLessons(id);}
 @PutMapping("/lessons/{id}") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public LessonView updateLesson(@PathVariable UUID id,@Valid @RequestBody LessonWrite r){return service.updateLesson(id,r);}
 @DeleteMapping("/lessons/{id}") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public ResponseEntity<Void> deleteLesson(@PathVariable UUID id){service.deleteLesson(id);return ResponseEntity.noContent().build();}
}
