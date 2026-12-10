package com.lms.reports;

import com.lms.reports.dto.ReportDtos.Bundle;
import com.lms.reports.dto.ReportDtos.StudentProgress;
import com.lms.reports.dto.ReportDtos.StudentReport;
import com.lms.reports.service.ReportService.UserStudent;
import com.lms.reports.service.ReportService;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/reports")
@io.swagger.v3.oas.annotations.security.SecurityRequirement(name="bearerAuth")
public class ReportController {
    private final ReportService reports;
    public ReportController(ReportService reports){this.reports=reports;}

    @GetMapping("/admin") @PreAuthorize("hasRole('ADMIN')")
    public Bundle admin(){return reports.admin();}

    @GetMapping("/admin/students/{id}") @PreAuthorize("hasRole('ADMIN')")
    public StudentReport adminStudent(@PathVariable UUID id){return reports.adminStudent(id);}

    @GetMapping("/admin/students") @PreAuthorize("hasRole('ADMIN')")
    public Page<UserStudent> adminStudents(@PageableDefault(size=50,sort="lastName") Pageable pageable){return reports.adminStudents(pageable);}

    @GetMapping("/teacher") @PreAuthorize("hasRole('TEACHER')")
    public Bundle teacher(){return reports.teacher();}

    @GetMapping("/teacher/courses/{courseId}/students") @PreAuthorize("hasRole('TEACHER')")
    public Page<StudentProgress> teacherStudents(@PathVariable UUID courseId,@PageableDefault(size=20,sort="createdAt") Pageable pageable){return reports.teacherStudents(courseId,pageable);}

    @GetMapping("/student") @PreAuthorize("hasRole('STUDENT')")
    public StudentReport student(){return reports.mine();}
}
