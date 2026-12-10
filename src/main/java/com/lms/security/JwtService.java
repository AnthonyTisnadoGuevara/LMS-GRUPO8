package com.lms.security;
import com.lms.users.entity.Profile; import io.jsonwebtoken.Jwts; import io.jsonwebtoken.security.Keys;
import javax.crypto.SecretKey; import java.nio.charset.StandardCharsets; import java.time.Instant; import java.util.Date; import java.util.UUID;
import org.springframework.beans.factory.annotation.Value; import org.springframework.stereotype.Component;
@Component
public class JwtService {
 private final SecretKey key; private final long accessExpiration;
 public JwtService(@Value("${lms.jwt.secret}") String secret,@Value("${lms.jwt.access-expiration}") long accessExpiration){
  if(secret==null||secret.isBlank()) throw new IllegalStateException("JWT_SECRET must be set to a base64 encoded secret");
  try { byte[] decoded=java.util.Base64.getDecoder().decode(secret); if(decoded.length<32) throw new IllegalArgumentException(); this.key=Keys.hmacShaKeyFor(decoded); }
  catch(IllegalArgumentException ex){throw new IllegalStateException("JWT_SECRET must be valid base64 containing at least 32 bytes",ex);}
  if(accessExpiration<60000) throw new IllegalStateException("JWT_ACCESS_EXPIRATION must be at least 60000 ms"); this.accessExpiration=accessExpiration;
 }
 public String createAccessToken(Profile profile){Instant now=Instant.now();return Jwts.builder().subject(profile.getId().toString()).claim("role",profile.getRole().name()).issuedAt(Date.from(now)).expiration(Date.from(now.plusMillis(accessExpiration))).signWith(key).compact();}
 public UUID subject(String token){return UUID.fromString(Jwts.parser().verifyWith(key).build().parseSignedClaims(token).getPayload().getSubject());}
 public long getAccessExpiration(){return accessExpiration;}
}
