package com.lms.security;

import com.lms.users.entity.Profile;
import com.lms.users.entity.Role;
import com.lms.users.repository.ProfileRepository;
import java.util.List;
import java.util.Map;
import org.springframework.core.convert.converter.Converter;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.authentication.AbstractAuthenticationToken;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;
import org.springframework.stereotype.Component;

/** Links a validated Cognito access token to an existing LMS profile. */
@Component
public class CognitoProfileAuthenticationConverter implements Converter<Jwt, AbstractAuthenticationToken> {
    private final ProfileRepository profiles;
    private final Map<Role, String> roleGroups;

    public CognitoProfileAuthenticationConverter(
            ProfileRepository profiles,
            @org.springframework.beans.factory.annotation.Value("${lms.auth.cognito.admin-group}") String adminGroup,
            @org.springframework.beans.factory.annotation.Value("${lms.auth.cognito.teacher-group}") String teacherGroup,
            @org.springframework.beans.factory.annotation.Value("${lms.auth.cognito.student-group}") String studentGroup) {
        this.profiles = profiles;
        this.roleGroups = Map.of(Role.ADMIN, adminGroup, Role.TEACHER, teacherGroup, Role.STUDENT, studentGroup);
        if (roleGroups.values().stream().anyMatch(value -> value == null || value.isBlank())
                || roleGroups.values().stream().distinct().count() != roleGroups.size()) {
            throw new IllegalStateException("Los grupos Cognito configurados deben ser distintos y no vacíos.");
        }
    }

    @Override
    public AbstractAuthenticationToken convert(Jwt jwt) {
        String subject = jwt.getSubject();
        if (subject == null || subject.isBlank()) throw new BadCredentialsException("El token Cognito no contiene sub.");
        Profile profile = profiles.findByCognitoSub(subject)
                .filter(Profile::isActive)
                .orElseThrow(() -> new BadCredentialsException("No existe un perfil LMS activo vinculado a este usuario Cognito."));

        List<String> groups = jwt.getClaimAsStringList("cognito:groups");
        String expectedGroup = roleGroups.get(profile.getRole());
        if (groups == null || !groups.contains(expectedGroup)) {
            throw new BadCredentialsException("El grupo Cognito no corresponde al rol del perfil LMS.");
        }
        var authorities = List.of(new org.springframework.security.core.authority.SimpleGrantedAuthority("ROLE_" + profile.getRole().name()));
        return new JwtAuthenticationToken(jwt, authorities, profile.getEmail());
    }
}
