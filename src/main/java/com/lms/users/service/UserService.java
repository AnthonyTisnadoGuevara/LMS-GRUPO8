package com.lms.users.service;
import com.lms.users.dto.UserDtos.*; import com.lms.users.entity.*; import com.lms.users.repository.ProfileRepository; import org.springframework.http.*; import org.springframework.security.crypto.password.PasswordEncoder; import org.springframework.stereotype.Service; import org.springframework.transaction.annotation.Transactional; import org.springframework.web.server.ResponseStatusException; import java.util.*;
@Service public class UserService {
 private final ProfileRepository profiles; private final PasswordEncoder encoder;
 public UserService(ProfileRepository p,PasswordEncoder e){profiles=p;encoder=e;}
 @Transactional public View create(Create r){String email=r.email().trim().toLowerCase();if(profiles.existsByEmailIgnoreCase(email))throw new ResponseStatusException(HttpStatus.CONFLICT,"El correo electrónico ya está registrado.");return view(profiles.save(new Profile(email,encoder.encode(r.password()),r.firstName().trim(),r.lastName().trim(),r.role())));}
 @Transactional(readOnly=true) public List<View> list(){return profiles.findAll().stream().map(UserService::view).toList();}
 @Transactional public View setRole(UUID id,Role role){Profile p=profiles.findById(id).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND,"No se encontró el usuario."));p.setRole(role);return view(p);}
 @Transactional public View setActive(UUID id,boolean active){Profile p=profiles.findById(id).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND,"No se encontró el usuario."));p.setActive(active);return view(p);}
 private static View view(Profile p){return new View(p.getId(),p.getEmail(),p.getFirstName(),p.getLastName(),p.getRole(),p.isActive());}
}
