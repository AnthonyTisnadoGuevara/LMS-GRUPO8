package com.lms.courses;
import com.lms.courses.dto.CourseDtos.*; import com.lms.courses.service.CourseService; import jakarta.validation.Valid; import org.springframework.http.*; import org.springframework.security.access.prepost.PreAuthorize; import org.springframework.web.bind.annotation.*; import java.util.*;
@RestController @io.swagger.v3.oas.annotations.security.SecurityRequirement(name="bearerAuth") @RequestMapping("/api/v1/courses")
public class CourseController {
 private final CourseService service; public CourseController(CourseService s){service=s;}
 @PostMapping @PreAuthorize("hasRole('ADMIN')") public ResponseEntity<View> create(@Valid @RequestBody Write request){return ResponseEntity.status(HttpStatus.CREATED).body(service.create(request));}
 @GetMapping public List<View> list(){return service.list();}
 @GetMapping("/{id}") public View get(@PathVariable UUID id){return service.get(id);}
 @PutMapping("/{id}") @PreAuthorize("hasRole('ADMIN')") public View update(@PathVariable UUID id,@Valid @RequestBody Write request){return service.update(id,request);}
 @DeleteMapping("/{id}") @PreAuthorize("hasRole('ADMIN')") public ResponseEntity<Void> deactivate(@PathVariable UUID id){service.deactivate(id);return ResponseEntity.noContent().build();}
 @PutMapping("/{id}/teachers/{teacherId}") @PreAuthorize("hasRole('ADMIN')") public List<Person> assign(@PathVariable UUID id,@PathVariable UUID teacherId){return service.assign(id,teacherId);}
 @DeleteMapping("/{id}/teachers/{teacherId}") @PreAuthorize("hasRole('ADMIN')") public List<Person> unassign(@PathVariable UUID id,@PathVariable UUID teacherId){return service.unassign(id,teacherId);}
}
