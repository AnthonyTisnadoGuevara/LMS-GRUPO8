package com.lms.security;
import com.lms.users.entity.Profile; import com.lms.users.repository.ProfileRepository;
import org.springframework.security.core.userdetails.*; import org.springframework.stereotype.Service;
@Service
public class ProfileUserDetailsService implements UserDetailsService {
 private final ProfileRepository profiles; public ProfileUserDetailsService(ProfileRepository profiles){this.profiles=profiles;}
 @Override public UserDetails loadUserByUsername(String email){Profile p=profiles.findByEmailIgnoreCase(email).orElseThrow(()->new UsernameNotFoundException("No se encontró el usuario."));
  return User.withUsername(p.getEmail()).password(p.getPasswordHash()).roles(p.getRole().name()).disabled(!p.isActive()).build(); }
}
