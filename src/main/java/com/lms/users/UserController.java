package com.lms.users;
import com.lms.users.dto.UserDtos.*; import com.lms.users.service.UserService; import jakarta.validation.Valid; import org.springframework.http.*; import org.springframework.security.access.prepost.PreAuthorize; import org.springframework.web.bind.annotation.*; import java.util.*;
@RestController @io.swagger.v3.oas.annotations.security.SecurityRequirement(name="bearerAuth") @RequestMapping("/api/v1/users") @PreAuthorize("hasRole('ADMIN')") public class UserController {
 private final UserService service; public UserController(UserService s){service=s;}
 @PostMapping public ResponseEntity<View> create(@Valid @RequestBody Create r){return ResponseEntity.status(HttpStatus.CREATED).body(service.create(r));}
 @GetMapping public List<View> list(){return service.list();}
 @PutMapping("/{id}/role") public View role(@PathVariable UUID id,@Valid @RequestBody RoleUpdate r){return service.setRole(id,r.role());}
 @PutMapping("/{id}/active") public View active(@PathVariable UUID id,@RequestParam boolean value){return service.setActive(id,value);}
}
