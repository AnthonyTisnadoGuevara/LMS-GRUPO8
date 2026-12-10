package com.lms.reports;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

import com.lms.assignments.repository.*;
import com.lms.common.AcademicAccess;
import com.lms.courses.repository.CourseRepository;
import com.lms.enrollments.EnrollmentRepository;
import com.lms.exams.repository.*;
import com.lms.grades.repository.GradeRepository;
import com.lms.reports.service.ReportService;
import com.lms.users.entity.*;
import com.lms.users.repository.ProfileRepository;
import java.util.*;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.server.ResponseStatusException;

class ReportServiceTest {
    CourseRepository courses=mock(CourseRepository.class);
    ProfileRepository profiles=mock(ProfileRepository.class);
    EnrollmentRepository enrollments=mock(EnrollmentRepository.class);
    AssignmentRepository assignments=mock(AssignmentRepository.class);
    SubmissionRepository submissions=mock(SubmissionRepository.class);
    ExamRepository exams=mock(ExamRepository.class);
    ExamAttemptRepository attempts=mock(ExamAttemptRepository.class);
    QuestionRepository questions=mock(QuestionRepository.class);
    GradeRepository grades=mock(GradeRepository.class);
    ReportService service=new ReportService(new AcademicAccess(profiles,courses,enrollments),profiles,courses,enrollments,assignments,submissions,exams,attempts,questions,grades);

    @AfterEach void clear(){SecurityContextHolder.clearContext();}
    private Profile authenticate(Role role,String email){
        Profile profile=mock(Profile.class);UUID id=UUID.randomUUID();when(profile.getId()).thenReturn(id);when(profile.getEmail()).thenReturn(email);when(profile.getRole()).thenReturn(role);
        SecurityContextHolder.getContext().setAuthentication(new UsernamePasswordAuthenticationToken(email,"",List.of()));when(profiles.findByEmailIgnoreCase(email)).thenReturn(Optional.of(profile));return profile;
    }

    @Test void teacherReportQueriesOnlyAssignedCourseSet(){
        Profile teacher=authenticate(Role.TEACHER,"teacher@test");when(courses.findDistinctByTeachers_Id(teacher.getId())).thenReturn(List.of());
        var report=service.teacher();assertTrue(report.courses().isEmpty());verify(courses).findDistinctByTeachers_Id(teacher.getId());verify(courses,never()).findAll();
    }

    @Test void studentCannotOpenAdministratorReport(){
        authenticate(Role.STUDENT,"student@test");assertThrows(ResponseStatusException.class,service::admin);verify(courses,never()).findAll();
    }
}
