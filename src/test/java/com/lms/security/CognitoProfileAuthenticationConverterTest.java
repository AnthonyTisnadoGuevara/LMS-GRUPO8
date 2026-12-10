package com.lms.security;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import com.lms.users.entity.Profile;
import com.lms.users.entity.Role;
import com.lms.users.repository.ProfileRepository;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.oauth2.jwt.Jwt;

class CognitoProfileAuthenticationConverterTest {
    private final ProfileRepository profiles = mock(ProfileRepository.class);
    private final CognitoProfileAuthenticationConverter converter =
            new CognitoProfileAuthenticationConverter(profiles, "LMS_ADMIN", "LMS_TEACHER", "LMS_STUDENT");

    @Test void usesDatabaseRoleAndProfileEmailAfterSubjectAndGroupMatch() {
        Profile profile = new Profile("teacher@example.test", "unused", "Teacher", "Example", Role.TEACHER);
        profile.setCognitoSub("cognito-sub-123");
        when(profiles.findByCognitoSub("cognito-sub-123")).thenReturn(Optional.of(profile));

        var authentication = converter.convert(jwt("cognito-sub-123", List.of("LMS_TEACHER")));

        assertEquals("teacher@example.test", authentication.getName());
        assertEquals("ROLE_TEACHER", authentication.getAuthorities().iterator().next().getAuthority());
    }

    @Test void rejectsGroupRoleMismatchAndUnknownSubject() {
        Profile profile = new Profile("teacher@example.test", "unused", "Teacher", "Example", Role.TEACHER);
        profile.setCognitoSub("cognito-sub-123");
        when(profiles.findByCognitoSub("cognito-sub-123")).thenReturn(Optional.of(profile));
        assertThrows(BadCredentialsException.class, () -> converter.convert(jwt("cognito-sub-123", List.of("LMS_ADMIN"))));
        assertThrows(BadCredentialsException.class, () -> converter.convert(jwt("unlinked-sub", List.of("LMS_TEACHER"))));
    }

    private Jwt jwt(String subject, List<String> groups) {
        Instant now = Instant.now();
        return Jwt.withTokenValue("test-token").header("alg", "RS256").subject(subject)
                .issuedAt(now).expiresAt(now.plusSeconds(300)).claim("cognito:groups", groups).build();
    }
}
