package com.lms.auth;

import com.lms.auth.dto.UserResponse;
import com.lms.users.repository.ProfileRepository;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/auth")
@ConditionalOnProperty(prefix = "lms.auth", name = "provider", havingValue = "cognito")
public class CognitoMeController {
    private final ProfileRepository profiles;

    public CognitoMeController(ProfileRepository profiles) { this.profiles = profiles; }

    @GetMapping("/me")
    @PreAuthorize("isAuthenticated()")
    public UserResponse me(Authentication authentication) {
        var profile = profiles.findByEmailIgnoreCase(authentication.getName())
                .filter(com.lms.users.entity.Profile::isActive)
                .orElseThrow(() -> new org.springframework.security.authentication.BadCredentialsException("Perfil LMS no disponible."));
        return new UserResponse(profile.getId(), profile.getEmail(), profile.getFirstName(), profile.getLastName(), profile.getRole().name());
    }
}
