package com.lms.enrollments;
import jakarta.validation.Valid; import org.springframework.http.*; import org.springframework.security.access.prepost.PreAuthorize; import org.springframework.web.bind.annotation.*; import java.util.*;
@RestController @io.swagger.v3.oas.annotations.security.SecurityRequirement(name="bearerAuth") @RequestMapping("/api/v1") public class EnrollmentController {
 private final EnrollmentService service; public EnrollmentController(EnrollmentService s){service=s;}
 @PostMapping("/courses/{courseId}/enrollments") @PreAuthorize("hasRole('ADMIN')") public ResponseEntity<EnrollmentDtos.View> enroll(@PathVariable UUID courseId,@Valid @RequestBody EnrollmentDtos.Create r){return ResponseEntity.status(HttpStatus.CREATED).body(service.enroll(courseId,r.studentId()));}
 @DeleteMapping("/courses/{courseId}/enrollments/{studentId}") @PreAuthorize("hasRole('ADMIN')") public ResponseEntity<Void> withdraw(@PathVariable UUID courseId,@PathVariable UUID studentId){service.withdraw(courseId,studentId);return ResponseEntity.noContent().build();}
 @GetMapping("/courses/{courseId}/enrollments") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public List<EnrollmentDtos.View> byCourse(@PathVariable UUID courseId){return service.byCourse(courseId);}
 @GetMapping("/enrollments/me") @PreAuthorize("hasRole('STUDENT')") public List<EnrollmentDtos.View> mine(){return service.mine();}
}
