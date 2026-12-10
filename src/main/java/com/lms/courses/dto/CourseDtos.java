package com.lms.courses.dto;
import jakarta.validation.constraints.*; import java.time.Instant; import java.util.*; import com.lms.common.AcademicEnums.CourseStatus;
public final class CourseDtos {
 private CourseDtos(){}
 public record Write(@NotBlank @Size(max=200) String name,@NotBlank @Size(max=40) String code,@Size(max=10000) String description,@Size(max=2000) String imageUrl,Instant startsAt,Instant endsAt,@NotNull CourseStatus status){}
 public record Person(UUID id,String email,String firstName,String lastName,String role){}
 public record View(UUID id,String name,String code,String description,String imageUrl,Instant startsAt,Instant endsAt,CourseStatus status,List<Person> teachers){}
}
