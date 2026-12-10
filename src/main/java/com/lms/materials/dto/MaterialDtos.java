package com.lms.materials.dto;
import jakarta.validation.constraints.*; import java.util.*;
public final class MaterialDtos {private MaterialDtos(){} public record Create(@NotBlank @Size(max=200) String title,@Size(max=10000) String description,@NotBlank @Pattern(regexp="https?://.+",message="La URL debe utilizar el protocolo HTTP o HTTPS.") String url){} public record View(UUID id,UUID courseId,UUID moduleId,UUID lessonId,String title,String description,String url){} }
