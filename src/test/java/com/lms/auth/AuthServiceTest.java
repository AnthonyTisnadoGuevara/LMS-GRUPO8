package com.lms.auth;
import com.lms.auth.dto.*; import com.lms.security.JwtService; import com.lms.users.entity.*; import com.lms.users.repository.*;
import org.junit.jupiter.api.Test; import org.springframework.security.authentication.*; import org.springframework.security.crypto.password.PasswordEncoder;
import java.time.Instant; import java.util.*;
import static org.junit.jupiter.api.Assertions.*; import static org.mockito.ArgumentMatchers.*; import static org.mockito.Mockito.*;
class AuthServiceTest {
 private final AuthenticationManager manager=mock(AuthenticationManager.class); private final ProfileRepository profiles=mock(ProfileRepository.class);
 private final RefreshTokenRepository tokens=mock(RefreshTokenRepository.class); private final PasswordEncoder encoder=mock(PasswordEncoder.class);
 private final JwtService jwt=new JwtService(Base64.getEncoder().encodeToString(new byte[32]),900000);
 private final AuthService service=new AuthService(manager,profiles,tokens,encoder,jwt,3600000);
 private Profile user(){Profile p=mock(Profile.class);when(p.getId()).thenReturn(UUID.randomUUID());when(p.getEmail()).thenReturn("student@example.com");when(p.getFirstName()).thenReturn("Alex");when(p.getLastName()).thenReturn("Student");when(p.getRole()).thenReturn(Role.STUDENT);when(p.isActive()).thenReturn(true);return p;}
 @Test void successfulLoginIssuesAccessAndRefreshTokens(){Profile p=user();String email="student@example.com";when(manager.authenticate(any())).thenReturn(new UsernamePasswordAuthenticationToken(email,null,List.of()));when(profiles.findByEmailIgnoreCase(email)).thenReturn(Optional.of(p));
  TokenResponse result=service.login(new LoginRequest(p.getEmail(),"long-password"));assertEquals("Bearer",result.tokenType());assertEquals(p.getEmail(),result.user().email());assertEquals(p.getId(),jwt.subject(result.accessToken()));assertNotNull(result.refreshToken());verify(tokens).save(any());}
 @Test void refreshRotatesAndRevokesPreviousToken(){Profile p=user();RefreshToken old=mock(RefreshToken.class);when(old.getProfile()).thenReturn(p);when(old.getExpiresAt()).thenReturn(Instant.now().plusSeconds(600));when(old.getRevokedAt()).thenReturn(null);
  when(tokens.findByTokenHash(anyString())).thenReturn(Optional.of(old));TokenResponse result=service.refresh(new RefreshRequest("old-secret"));assertEquals(p.getId(),jwt.subject(result.accessToken()));verify(old).revoke();verify(tokens).save(any());}
 @Test void logoutRevokesMatchingRefreshToken(){RefreshToken token=mock(RefreshToken.class);when(tokens.findByTokenHash(anyString())).thenReturn(Optional.of(token));service.logout(new RefreshRequest("refresh-secret"));verify(token).revoke();}
}
