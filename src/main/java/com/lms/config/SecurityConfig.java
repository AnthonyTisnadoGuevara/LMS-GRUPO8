package com.lms.config;
import com.lms.security.JwtAuthenticationFilter; import org.springframework.beans.factory.annotation.Value; import org.springframework.context.annotation.*; import org.springframework.http.HttpMethod;
import org.springframework.security.authentication.*; import org.springframework.security.config.annotation.authentication.configuration.AuthenticationConfiguration;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity; import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy; import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder; import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.*; import org.springframework.security.web.authentication.HttpStatusEntryPoint; import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter; import org.springframework.security.web.header.writers.ReferrerPolicyHeaderWriter.ReferrerPolicy; import org.springframework.web.cors.*; import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
@Configuration @EnableMethodSecurity @ConditionalOnProperty(prefix="lms.auth",name="provider",havingValue="local",matchIfMissing=true)
public class SecurityConfig {
 @Bean SecurityFilterChain filterChain(HttpSecurity http,JwtAuthenticationFilter jwt)throws Exception{
  return http.csrf(c->c.disable()).cors(org.springframework.security.config.Customizer.withDefaults()).headers(h->h.frameOptions(f->f.deny()).referrerPolicy(r->r.policy(ReferrerPolicy.STRICT_ORIGIN_WHEN_CROSS_ORIGIN))).sessionManagement(s->s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
   .exceptionHandling(e->e.authenticationEntryPoint(new HttpStatusEntryPoint(org.springframework.http.HttpStatus.UNAUTHORIZED)))
   .authorizeHttpRequests(a->a.requestMatchers("/api/v1/auth/**","/v3/api-docs/**","/swagger-ui/**","/swagger-ui.html","/actuator/health").permitAll().requestMatchers(HttpMethod.OPTIONS,"/**").permitAll().anyRequest().authenticated())
   .addFilterBefore(jwt,UsernamePasswordAuthenticationFilter.class).build(); }
 @Bean CorsConfigurationSource corsConfigurationSource(@Value("${lms.frontend.origin:http://localhost:5173}") String frontendOrigin){
  CorsConfiguration config=new CorsConfiguration();
  config.setAllowedOrigins(java.util.List.of(frontendOrigin));
  config.setAllowedMethods(java.util.List.of("GET","POST","PUT","DELETE","OPTIONS"));
  config.setAllowedHeaders(java.util.List.of("Authorization","Content-Type","Accept"));
  config.setAllowCredentials(false);
  config.setMaxAge(3600L);
  UrlBasedCorsConfigurationSource source=new UrlBasedCorsConfigurationSource();
  source.registerCorsConfiguration("/api/**",config);
  return source;
 }
 @Bean PasswordEncoder passwordEncoder(){return new BCryptPasswordEncoder(12);}
 @Bean AuthenticationManager authenticationManager(AuthenticationConfiguration c)throws Exception{return c.getAuthenticationManager();}
}
