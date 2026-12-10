package com.lms.auth;
import com.lms.auth.dto.*; import jakarta.validation.Valid; import org.springframework.http.*; import org.springframework.web.bind.annotation.*;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
@RestController @RequestMapping("/api/v1/auth")
@ConditionalOnProperty(prefix="lms.auth",name="provider",havingValue="local",matchIfMissing=true)
public class AuthController {
 private final AuthService service; public AuthController(AuthService service){this.service=service;}
 @PostMapping("/login") public TokenResponse login(@Valid @RequestBody LoginRequest request){return service.login(request);}
 @PostMapping("/refresh") public TokenResponse refresh(@Valid @RequestBody RefreshRequest request){return service.refresh(request);}
 @PostMapping("/logout") public ResponseEntity<Void> logout(@Valid @RequestBody RefreshRequest request){service.logout(request);return ResponseEntity.noContent().build();}
}
