package com.lms.assignments;
import com.lms.assignments.dto.AssignmentDtos.*; import com.lms.assignments.service.AssignmentService; import jakarta.validation.Valid; import org.springframework.http.*; import org.springframework.security.access.prepost.PreAuthorize; import org.springframework.web.bind.annotation.*; import java.util.*;
@RestController @io.swagger.v3.oas.annotations.security.SecurityRequirement(name="bearerAuth") @RequestMapping("/api/v1") public class AssignmentController {
 private final AssignmentService service; public AssignmentController(AssignmentService s){service=s;}
 @PostMapping("/assignments") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public ResponseEntity<View> create(@Valid @RequestBody Create r){return ResponseEntity.status(HttpStatus.CREATED).body(service.create(r));}
 @PutMapping("/assignments/{id}") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public View update(@PathVariable UUID id,@Valid @RequestBody Update r){return service.update(id,r);}
 @DeleteMapping("/assignments/{id}") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public ResponseEntity<Void> close(@PathVariable UUID id){service.close(id);return ResponseEntity.noContent().build();}
 @GetMapping("/courses/{courseId}/assignments") public List<View> list(@PathVariable UUID courseId){return service.list(courseId);}
 @PostMapping("/assignments/{id}/submissions") @PreAuthorize("hasRole('STUDENT')") public ResponseEntity<SubmissionView> submit(@PathVariable UUID id,@Valid @RequestBody Submit r){return ResponseEntity.status(HttpStatus.CREATED).body(service.submit(id,r));}
 @GetMapping("/assignments/{id}/submissions/me") @PreAuthorize("hasRole('STUDENT')") public SubmissionView mine(@PathVariable UUID id){return service.mine(id);}
 @GetMapping("/assignments/{id}/submissions") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public List<SubmissionView> submissions(@PathVariable UUID id){return service.submissions(id);}
 @PostMapping("/submissions/{id}/grade") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public SubmissionView grade(@PathVariable UUID id,@Valid @RequestBody GradeRequest r){return service.grade(id,r);}
}
