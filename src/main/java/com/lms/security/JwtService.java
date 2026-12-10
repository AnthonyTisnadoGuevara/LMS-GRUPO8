package com.lms.security;
import com.lms.users.entity.Profile; import io.jsonwebtoken.Jwts; import io.jsonwebtoken.security.Keys;
import javax.crypto.SecretKey; import java.nio.charset.StandardCharsets; import java.time.Instant; import java.util.Date; import java.util.UUID;
import org.springframework.beans.factory.annotation.Value; import org.springframework.stereotype.Component;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
@Component
@ConditionalOnProperty(prefix="lms.auth",name="provider",havingValue="local",matchIfMissing=true)
public class JwtService {
 private final SecretKey key; private final long accessExpiration;
 public JwtService(@Value("${lms.jwt.secret}") String secret,@Value("${lms.jwt.access-expiration}") long accessExpiration){
  if(secret==null||secret.isBlank()) throw new IllegalStateException("Debe configurar JWT_SECRET con un secreto codificado en Base64.");
  try { byte[] decoded=java.util.Base64.getDecoder().decode(secret); if(decoded.length<32) throw new IllegalArgumentException(); this.key=Keys.hmacShaKeyFor(decoded); }
  catch(IllegalArgumentException ex){throw new IllegalStateException("JWT_SECRET debe contener un valor Base64 válido de al menos 32 bytes.",ex);}
  if(accessExpiration<60000) throw new IllegalStateException("JWT_ACCESS_EXPIRATION debe ser como mínimo de 60000 ms."); this.accessExpiration=accessExpiration;
 }
 public String createAccessToken(Profile profile){Instant now=Instant.now();return Jwts.builder().subject(profile.getId().toString()).claim("role",profile.getRole().name()).issuedAt(Date.from(now)).expiration(Date.from(now.plusMillis(accessExpiration))).signWith(key).compact();}
 public UUID subject(String token){return UUID.fromString(Jwts.parser().verifyWith(key).build().parseSignedClaims(token).getPayload().getSubject());}
 public long getAccessExpiration(){return accessExpiration;}
}
