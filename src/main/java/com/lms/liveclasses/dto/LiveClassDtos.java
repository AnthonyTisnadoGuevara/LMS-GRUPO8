package com.lms.liveclasses.dto;
import jakarta.validation.constraints.*; import java.time.Instant; import java.util.UUID;
public final class LiveClassDtos {private LiveClassDtos(){} public record Create(@NotNull UUID courseId,@NotBlank @Size(max=200) String title,@Size(max=10000) String description,@NotNull Instant startsAt,@Min(1) int durationMinutes,@NotBlank @Pattern(regexp="https?://.+",message="URL must use http or https") String accessUrl){} public record View(UUID id,UUID courseId,String title,String description,Instant startsAt,int durationMinutes,String accessUrl,String status){} }
