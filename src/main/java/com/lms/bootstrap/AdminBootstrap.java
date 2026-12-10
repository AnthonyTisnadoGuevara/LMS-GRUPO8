package com.lms.bootstrap;
import com.lms.users.entity.*; import com.lms.users.repository.ProfileRepository; import org.springframework.boot.*; import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty; import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder; import org.springframework.stereotype.Component;
@Component @ConditionalOnProperty(prefix="lms.bootstrap",name="enabled",havingValue="true")
public class AdminBootstrap implements ApplicationRunner {
 private final ProfileRepository profiles; private final PasswordEncoder encoder; private final String email,password;
 public AdminBootstrap(ProfileRepository profiles,PasswordEncoder encoder,@Value("${lms.bootstrap.email}") String email,@Value("${lms.bootstrap.password}") String password){this.profiles=profiles;this.encoder=encoder;this.email=email;this.password=password;}
 @Override public void run(ApplicationArguments args){if(email.isBlank()||password.length()<16)throw new IllegalStateException("Configure BOOTSTRAP_ADMIN_EMAIL y una BOOTSTRAP_ADMIN_PASSWORD de al menos 16 caracteres.");
  if(!profiles.existsByEmailIgnoreCase(email))profiles.save(new Profile(email,encoder.encode(password),"System","Administrator",Role.ADMIN)); }
}
