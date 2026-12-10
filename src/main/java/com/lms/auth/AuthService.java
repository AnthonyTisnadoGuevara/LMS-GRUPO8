package com.lms.auth;
import com.lms.auth.dto.*; import com.lms.security.JwtService; import com.lms.users.entity.*; import com.lms.users.repository.*;
import org.springframework.security.authentication.*; import org.springframework.security.core.Authentication; import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service; import org.springframework.transaction.annotation.Transactional;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import java.nio.charset.StandardCharsets; import java.security.*; import java.time.Instant; import java.util.Base64;
@Service
@ConditionalOnProperty(prefix="lms.auth",name="provider",havingValue="local",matchIfMissing=true)
public class AuthService {
 private final AuthenticationManager manager; private final ProfileRepository profiles; private final RefreshTokenRepository tokens; private final PasswordEncoder encoder; private final JwtService jwt; private final long refreshExpiration;
 public AuthService(AuthenticationManager manager,ProfileRepository profiles,RefreshTokenRepository tokens,PasswordEncoder encoder,JwtService jwt,@org.springframework.beans.factory.annotation.Value("${lms.jwt.refresh-expiration}") long refreshExpiration){this.manager=manager;this.profiles=profiles;this.tokens=tokens;this.encoder=encoder;this.jwt=jwt;this.refreshExpiration=refreshExpiration;if(refreshExpiration<60000)throw new IllegalStateException("JWT_REFRESH_EXPIRATION debe ser como mínimo de 60000 ms.");}
 @Transactional public TokenResponse login(LoginRequest request){Authentication auth=manager.authenticate(new UsernamePasswordAuthenticationToken(request.email().trim().toLowerCase(),request.password())); Profile p=profiles.findByEmailIgnoreCase(auth.getName()).orElseThrow();return issue(p);}
 @Transactional public TokenResponse refresh(RefreshRequest request){String hash=hash(request.refreshToken());RefreshToken old=tokens.findByTokenHash(hash).orElseThrow(()->new BadCredentialsException("El token de renovación no es válido."));
  if(old.getRevokedAt()!=null||old.getExpiresAt().isBefore(Instant.now())||!old.getProfile().isActive())throw new BadCredentialsException("El token de renovación no es válido.");
  Profile profile=old.getProfile(); old.revoke(); return issue(profile); }
 @Transactional public void logout(RefreshRequest request){tokens.findByTokenHash(hash(request.refreshToken())).ifPresent(RefreshToken::revoke);}
 private TokenResponse issue(Profile p){String raw=Base64.getUrlEncoder().withoutPadding().encodeToString(randomBytes());tokens.save(new RefreshToken(p,hash(raw),Instant.now().plusMillis(refreshExpiration)));return new TokenResponse(jwt.createAccessToken(p),raw,"Bearer",jwt.getAccessExpiration()/1000,new UserResponse(p.getId(),p.getEmail(),p.getFirstName(),p.getLastName(),p.getRole().name()));}
 private byte[] randomBytes(){byte[] bytes=new byte[48];new SecureRandom().nextBytes(bytes);return bytes;}
 private String hash(String raw){try{return java.util.HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(raw.getBytes(StandardCharsets.UTF_8)));}catch(NoSuchAlgorithmException e){throw new IllegalStateException(e);}}
}
