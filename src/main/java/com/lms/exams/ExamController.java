package com.lms.exams;
import com.lms.exams.dto.ExamDtos.*; import com.lms.exams.service.ExamService; import jakarta.validation.Valid; import org.springframework.http.*; import org.springframework.security.access.prepost.PreAuthorize; import org.springframework.web.bind.annotation.*; import java.util.*; import java.math.BigDecimal;
@RestController @io.swagger.v3.oas.annotations.security.SecurityRequirement(name="bearerAuth") @RequestMapping("/api/v1") public class ExamController {
 private final ExamService service; public ExamController(ExamService s){service=s;}
 @PostMapping("/exams") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public ResponseEntity<ExamView> create(@Valid @RequestBody Create r){return ResponseEntity.status(HttpStatus.CREATED).body(service.create(r));}
 @PutMapping("/exams/{id}") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public ExamView update(@PathVariable UUID id,@Valid @RequestBody Update r){return service.update(id,r);}
 @DeleteMapping("/exams/{id}") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public ResponseEntity<Void> close(@PathVariable UUID id){service.close(id);return ResponseEntity.noContent().build();}
 @GetMapping("/courses/{courseId}/exams") public List<ExamView> list(@PathVariable UUID courseId){return service.list(courseId);}
 @PostMapping("/exams/{id}/questions") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public ResponseEntity<SolutionView> question(@PathVariable UUID id,@Valid @RequestBody QuestionCreate r){return ResponseEntity.status(HttpStatus.CREATED).body(service.addQuestion(id,r));}
 @PutMapping("/questions/{id}") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public SolutionView updateQuestion(@PathVariable UUID id,@Valid @RequestBody QuestionCreate r){return service.updateQuestion(id,r);}
 @DeleteMapping("/questions/{id}") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public ResponseEntity<Void> deleteQuestion(@PathVariable UUID id){service.deleteQuestion(id);return ResponseEntity.noContent().build();}
 @GetMapping("/exams/{id}/questions") @PreAuthorize("hasRole('STUDENT')") public List<QuestionView> questions(@PathVariable UUID id){return service.studentQuestions(id);}
 @GetMapping("/exams/{id}/solutions") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public List<SolutionView> solutions(@PathVariable UUID id){return service.solutions(id);}
 @PostMapping("/exams/{id}/attempts") @PreAuthorize("hasRole('STUDENT')") public ResponseEntity<AttemptView> start(@PathVariable UUID id){return ResponseEntity.status(HttpStatus.CREATED).body(service.start(id));}
 @GetMapping("/exams/{id}/attempts/active") @PreAuthorize("hasRole('STUDENT')") public ActiveAttemptView active(@PathVariable UUID id){return service.active(id);}
 @GetMapping("/exams/{id}/attempts/me") @PreAuthorize("hasRole('STUDENT')") public List<AttemptView> myAttempts(@PathVariable UUID id){return service.myAttempts(id);}
 @PutMapping("/attempts/{id}/answers/{questionId}") @PreAuthorize("hasRole('STUDENT')") public AnswerSavedView saveAnswer(@PathVariable UUID id,@PathVariable UUID questionId,@Valid @RequestBody SaveAnswer r){return service.saveAnswer(id,questionId,r);}
 @GetMapping("/exams/{id}/attempts") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public org.springframework.data.domain.Page<AttemptReviewView> attempts(@PathVariable UUID id,org.springframework.data.domain.Pageable pageable){return service.reviewAttempts(id,pageable);}
 @PostMapping("/attempts/{id}/submit") @PreAuthorize("hasRole('STUDENT')") public AttemptView submit(@PathVariable UUID id,@Valid @RequestBody Submit r){return service.submit(id,r);}
 @GetMapping("/attempts/{id}") @PreAuthorize("hasRole('STUDENT')") public AttemptView myAttempt(@PathVariable UUID id){return service.myAttempt(id);}
 @PostMapping("/attempts/{id}/grade") @PreAuthorize("hasAnyRole('ADMIN','TEACHER')") public AttemptView grade(@PathVariable UUID id,@Valid @RequestBody ManualGradeRequest request){return service.grade(id,request);}
}
