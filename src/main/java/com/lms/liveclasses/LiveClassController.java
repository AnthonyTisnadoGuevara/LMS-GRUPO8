package com.lms.liveclasses;
import com.lms.liveclasses.dto.LiveClassDtos.*; import com.lms.liveclasses.service.LiveClassService; import jakarta.validation.Valid; import org.springframework.http.*; import org.springframework.security.access.prepost.PreAuthorize; import org.springframework.web.bind.annotation.*; import java.util.*;
@RestController @io.swagger.v3.oas.annotations.security.SecurityRequirement(name="bearerAuth") @RequestMapping("/api/v1") public class LiveClassController {
 private final LiveClassService service; public LiveClassController(LiveClassService s){service=s;}
 @PostMapping("/live-classes") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public ResponseEntity<View> create(@Valid @RequestBody Create r){return ResponseEntity.status(HttpStatus.CREATED).body(service.create(r));}
 @GetMapping("/courses/{courseId}/live-classes") public List<View> list(@PathVariable UUID courseId){return service.list(courseId);}
}
