package com.lms.exception;
import org.springframework.http.*; import org.springframework.security.authentication.*; import org.springframework.web.bind.MethodArgumentNotValidException; import org.springframework.web.bind.annotation.*;
import java.time.Instant; import java.util.*;
@RestControllerAdvice
public class GlobalExceptionHandler {
 @ExceptionHandler({BadCredentialsException.class,DisabledException.class}) ResponseEntity<Map<String,Object>> unauthorized(RuntimeException e){return response(HttpStatus.UNAUTHORIZED,"Las credenciales no son válidas o la cuenta está inactiva.");}
 @ExceptionHandler(MethodArgumentNotValidException.class) ResponseEntity<Map<String,Object>> invalid(MethodArgumentNotValidException e){return response(HttpStatus.BAD_REQUEST,"Los datos de la solicitud no superan la validación.");}
 private ResponseEntity<Map<String,Object>> response(HttpStatus s,String message){return ResponseEntity.status(s).body(Map.of("timestamp",Instant.now().toString(),"status",s.value(),"error",s.getReasonPhrase(),"message",message));}
}
