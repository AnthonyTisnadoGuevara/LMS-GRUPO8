package com.lms.users.dto;
import com.lms.users.entity.Role; import jakarta.validation.constraints.*; import java.util.UUID;
public final class UserDtos {private UserDtos(){} public record Create(@NotBlank @Email @Size(max=320) String email,@NotBlank @Size(min=12,max=100) String password,@NotBlank @Size(max=100) String firstName,@NotBlank @Size(max=100) String lastName,@NotNull Role role){} public record RoleUpdate(@NotNull Role role){} public record View(UUID id,String email,String firstName,String lastName,Role role,boolean active){} }
