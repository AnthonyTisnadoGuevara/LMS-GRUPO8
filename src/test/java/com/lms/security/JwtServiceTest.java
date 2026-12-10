package com.lms.security;
import com.lms.users.entity.Profile; import com.lms.users.entity.Role; import io.jsonwebtoken.JwtException; import org.junit.jupiter.api.Test;
import java.util.UUID; import static org.junit.jupiter.api.Assertions.*; import static org.mockito.Mockito.*;
class JwtServiceTest {
 private JwtService service(){return new JwtService(java.util.Base64.getEncoder().encodeToString(new byte[32]),900000);}
 @Test void createsAndValidatesSignedAccessToken(){var user=mock(Profile.class);when(user.getId()).thenReturn(UUID.randomUUID());when(user.getRole()).thenReturn(Role.TEACHER);
  String token=service().createAccessToken(user);assertEquals(user.getId(),service().subject(token));}
 @Test void rejectsTamperedToken(){assertThrows(JwtException.class,()->service().subject("not.a.valid.jwt"));}
 @Test void refusesMissingOrShortSecret(){assertThrows(IllegalStateException.class,()->new JwtService("",900000));assertThrows(IllegalStateException.class,()->new JwtService(java.util.Base64.getEncoder().encodeToString(new byte[16]),900000));}
}
