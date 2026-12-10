package com.lms.materials;
import com.lms.materials.dto.MaterialDtos.*; import com.lms.materials.service.MaterialService; import jakarta.validation.Valid; import org.springframework.http.*; import org.springframework.security.access.prepost.PreAuthorize; import org.springframework.web.bind.annotation.*; import java.util.*;
@RestController @io.swagger.v3.oas.annotations.security.SecurityRequirement(name="bearerAuth") @RequestMapping("/api/v1") public class MaterialController {
 private final MaterialService service; public MaterialController(MaterialService s){service=s;}
 @PostMapping("/lessons/{lessonId}/materials") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public ResponseEntity<View> create(@PathVariable UUID lessonId,@Valid @RequestBody Create r){return ResponseEntity.status(HttpStatus.CREATED).body(service.create(lessonId,r));}
 @GetMapping("/courses/{courseId}/materials") public List<View> list(@PathVariable UUID courseId){return service.list(courseId);}
}
