package com.lms.modules.dto;
import jakarta.validation.constraints.*; import java.util.*;
public final class ModuleDtos {private ModuleDtos(){}
 public record Write(@NotBlank @Size(max=200) String title,@Size(max=10000) String description,@Min(0) int position,boolean published){}
 public record LessonWrite(@NotBlank @Size(max=200) String title,@Size(max=50000) String content,@Min(0) int position,boolean published){}
 public record LessonView(UUID id,String title,String content,int position,boolean published){}
 public record View(UUID id,UUID courseId,String title,String description,int position,boolean published,List<LessonView> lessons){}
}
