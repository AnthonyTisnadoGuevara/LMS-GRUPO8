package com.lms.attendance;
import com.lms.attendance.dto.AttendanceDtos.*; import com.lms.attendance.service.AttendanceService; import jakarta.validation.Valid; import org.springframework.http.*; import org.springframework.security.access.prepost.PreAuthorize; import org.springframework.web.bind.annotation.*; import java.util.*;
@RestController @io.swagger.v3.oas.annotations.security.SecurityRequirement(name="bearerAuth") @RequestMapping("/api/v1") public class AttendanceController {
 private final AttendanceService service; public AttendanceController(AttendanceService s){service=s;}
 @PostMapping("/live-classes/{id}/attendance") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public View mark(@PathVariable UUID id,@Valid @RequestBody Mark r){return service.mark(id,r);}
 @GetMapping("/attendance/me") @PreAuthorize("hasRole('STUDENT')") public List<View> mine(){return service.mine();}
 @GetMapping("/courses/{courseId}/students/{studentId}/attendance") public List<View> byStudent(@PathVariable UUID courseId,@PathVariable UUID studentId){return service.byCourse(courseId,studentId);}
}
