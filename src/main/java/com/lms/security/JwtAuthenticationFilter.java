package com.lms.security;
import com.lms.users.entity.Profile; import com.lms.users.repository.ProfileRepository;
import io.jsonwebtoken.JwtException; import jakarta.servlet.*; import jakarta.servlet.http.*;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken; import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component; import org.springframework.web.filter.OncePerRequestFilter;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import java.io.IOException;
@Component
@ConditionalOnProperty(prefix="lms.auth",name="provider",havingValue="local",matchIfMissing=true)
public class JwtAuthenticationFilter extends OncePerRequestFilter {
 private final JwtService jwt; private final ProfileRepository profiles;
 public JwtAuthenticationFilter(JwtService jwt,ProfileRepository profiles){this.jwt=jwt;this.profiles=profiles;}
 @Override protected void doFilterInternal(HttpServletRequest req,HttpServletResponse res,FilterChain chain)throws ServletException,IOException{
  String header=req.getHeader("Authorization");
  if(header!=null&&header.startsWith("Bearer ")&&SecurityContextHolder.getContext().getAuthentication()==null){
   try{Profile profile=profiles.findById(jwt.subject(header.substring(7))).orElse(null);
    if(profile!=null&&profile.isActive()){var auth=new UsernamePasswordAuthenticationToken(profile.getEmail(),null,java.util.List.of(new org.springframework.security.core.authority.SimpleGrantedAuthority("ROLE_"+profile.getRole().name()))); SecurityContextHolder.getContext().setAuthentication(auth);}
   }catch(JwtException|IllegalArgumentException ignored){SecurityContextHolder.clearContext();}
  } chain.doFilter(req,res);
 }
}
