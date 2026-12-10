package com.lms.grades;
import com.lms.grades.dto.GradeDtos.*; import com.lms.grades.service.GradeService; import jakarta.validation.Valid; import org.springframework.http.*; import org.springframework.security.access.prepost.PreAuthorize; import org.springframework.web.bind.annotation.*; import java.util.*;
@RestController @io.swagger.v3.oas.annotations.security.SecurityRequirement(name="bearerAuth") @RequestMapping("/api/v1") public class GradeController {
 private final GradeService service; public GradeController(GradeService s){service=s;}
 @PostMapping("/courses/{courseId}/grades") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public ResponseEntity<View> create(@PathVariable UUID courseId,@Valid @RequestBody Create r){return ResponseEntity.status(HttpStatus.CREATED).body(service.create(courseId,r));}
 @GetMapping("/grades/me") @PreAuthorize("hasRole('STUDENT')") public List<View> mine(){return service.mine();}
 @GetMapping("/courses/{courseId}/grades") public List<View> course(@PathVariable UUID courseId){return service.byCourse(courseId,null);}
 @GetMapping("/courses/{courseId}/students/{studentId}/grades") public List<View> student(@PathVariable UUID courseId,@PathVariable UUID studentId){return service.byCourse(courseId,studentId);}
}
