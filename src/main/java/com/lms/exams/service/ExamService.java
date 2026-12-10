package com.lms.exams.service;

import com.lms.common.AcademicAccess;
import com.lms.common.AcademicEnums.*;
import com.lms.courses.entity.Course;
import com.lms.courses.repository.CourseRepository;
import com.lms.exams.dto.ExamDtos.*;
import com.lms.exams.entity.*;
import com.lms.exams.repository.*;
import com.lms.grades.entity.Grade;
import com.lms.grades.repository.GradeRepository;
import com.lms.modules.entity.LearningModule;
import com.lms.modules.repository.LearningModuleRepository;
import com.lms.users.entity.Profile;
import com.lms.users.entity.Role;
import java.math.BigDecimal;
import java.time.Duration;
import java.time.Instant;
import java.util.*;
import java.util.stream.Collectors;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class ExamService {
    private final ExamRepository exams;
    private final QuestionRepository questions;
    private final AnswerOptionRepository options;
    private final ExamAttemptRepository attempts;
    private final ExamAnswerRepository answers;
    private final ExamAnswerOptionRepository selected;
    private final LearningModuleRepository modules;
    private final CourseRepository courses;
    private final GradeRepository grades;
    private final AcademicAccess access;

    public ExamService(ExamRepository exams, QuestionRepository questions, AnswerOptionRepository options,
                       ExamAttemptRepository attempts, ExamAnswerRepository answers,
                       ExamAnswerOptionRepository selected, LearningModuleRepository modules,
                       CourseRepository courses, GradeRepository grades, AcademicAccess access) {
        this.exams = exams; this.questions = questions; this.options = options; this.attempts = attempts;
        this.answers = answers; this.selected = selected; this.modules = modules; this.courses = courses;
        this.grades = grades; this.access = access;
    }

    @Transactional
    public ExamView create(Create request) {
        Course course = access.course(request.courseId());
        access.manageCourse(course);
        validateWindow(request.opensAt(), request.closesAt());
        LearningModule module = moduleForCourse(request.moduleId(), course);
        Exam exam = new Exam(course, module, request.title(), request.description(), request.opensAt(), request.closesAt(),
                request.durationMinutes(), request.maxAttempts(), request.randomizeQuestions(), access.actor());
        exam.publish();
        return view(exams.save(exam));
    }

    @Transactional
    public ExamView update(UUID examId, Update request) {
        Exam exam = exam(examId);
        access.manageCourse(exam.getCourse());
        if (attempts.existsByExam_Id(examId)) throw conflict("No se puede editar un examen después de iniciar un intento.");
        validateWindow(request.opensAt(), request.closesAt());
        exam.update(request.title(), request.description(), request.opensAt(), request.closesAt(),
                request.durationMinutes(), request.maxAttempts(), request.randomizeQuestions());
        return view(exam);
    }

    @Transactional
    public void close(UUID examId) {
        Exam exam = exam(examId);
        access.manageCourse(exam.getCourse());
        exam.close();
    }

    @Transactional(readOnly = true)
    public List<ExamView> list(UUID courseId) {
        Course course = access.course(courseId);
        access.readCourse(course);
        return exams.findByCourse_IdOrderByOpensAt(courseId).stream()
                .filter(e -> access.actor().getRole() != Role.STUDENT || e.getStatus() == ExamStatus.PUBLISHED)
                .map(ExamService::view).toList();
    }

    @Transactional
    public SolutionView addQuestion(UUID examId, QuestionCreate request) {
        Exam exam = exam(examId);
        access.manageCourse(exam.getCourse());
        ensureQuestionsEditable(examId);
        validateOptions(request);
        Question question = questions.save(new Question(exam, request.type(), request.prompt(), request.points(), request.position()));
        List<AnswerOption> saved = options.saveAll(optionEntities(question, request.options()));
        return solution(question, saved);
    }

    @Transactional
    public SolutionView updateQuestion(UUID questionId, QuestionCreate request) {
        Question question = questions.findById(questionId).orElseThrow(() -> notFound("No se encontró la pregunta."));
        access.manageCourse(question.getExam().getCourse());
        ensureQuestionsEditable(question.getExam().getId());
        validateOptions(request);
        question.update(request.type(), request.prompt(), request.points(), request.position());
        options.deleteAll(options.findByQuestion_IdOrderByPosition(questionId));
        List<AnswerOption> saved = options.saveAll(optionEntities(question, request.options()));
        return solution(question, saved);
    }

    @Transactional
    public void deleteQuestion(UUID questionId) {
        Question question = questions.findById(questionId).orElseThrow(() -> notFound("No se encontró la pregunta."));
        access.manageCourse(question.getExam().getCourse());
        ensureQuestionsEditable(question.getExam().getId());
        options.deleteAll(options.findByQuestion_IdOrderByPosition(questionId));
        questions.delete(question);
    }

    @Transactional(readOnly = true)
    public List<QuestionView> studentQuestions(UUID examId) {
        Exam exam = exam(examId);
        access.requireStudent();
        access.enrollment(exam.getCourse().getId());
        if (attempts.findFirstByExam_IdAndStudent_IdAndStatus(examId, access.actor().getId(), AttemptStatus.IN_PROGRESS).isEmpty())
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Primero debe iniciar un intento del examen.");
        return questions.findByExam_IdOrderByPosition(examId).stream().map(this::questionView).toList();
    }

    @Transactional(readOnly = true)
    public List<SolutionView> solutions(UUID examId) {
        Exam exam = exam(examId);
        access.manageCourse(exam.getCourse());
        return questions.findByExam_IdOrderByPosition(examId).stream()
                .map(q -> solution(q, options.findByQuestion_IdOrderByPosition(q.getId()))).toList();
    }

    @Transactional
    public AttemptView start(UUID examId) {
        access.requireStudent();
        Exam exam = exams.lockById(examId).orElseThrow(() -> notFound("No se encontró el examen."));
        Profile student = access.actor();
        access.enrollment(exam.getCourse().getId());
        Instant now = Instant.now();
        Optional<ExamAttempt> current = attempts.findFirstByExam_IdAndStudent_IdAndStatus(examId, student.getId(), AttemptStatus.IN_PROGRESS);
        if (current.isPresent()) {
            ExamAttempt active = current.get();
            if (now.isBefore(active.getDeadlineAt())) return attemptView(active, true);
            expire(active);
        }
        if (exam.getStatus() != ExamStatus.PUBLISHED || exam.getOpensAt() != null && now.isBefore(exam.getOpensAt())
                || exam.getClosesAt() != null && !now.isBefore(exam.getClosesAt())) throw conflict("Exam is not open");
        if (questions.findByExam_IdOrderByPosition(examId).isEmpty()) throw conflict("Exam has no questions");
        List<ExamAttempt> previous = attempts.findByStudent_IdAndExam_Id(student.getId(), examId);
        if (previous.size() >= exam.getMaxAttempts()) throw conflict("Se alcanzó el máximo de intentos permitidos.");
        Instant deadline = now.plus(Duration.ofMinutes(exam.getDurationMinutes()));
        if (exam.getClosesAt() != null && deadline.isAfter(exam.getClosesAt())) deadline = exam.getClosesAt();
        ExamAttempt attempt = attempts.save(new ExamAttempt(exam, student, previous.size() + 1, now, deadline));
        return attemptView(attempt, true);
    }

    @Transactional(readOnly = false)
    public ActiveAttemptView active(UUID examId) {
        access.requireStudent();
        Exam exam = exam(examId);
        Profile student = access.actor();
        access.enrollment(exam.getCourse().getId());
        ExamAttempt attempt = attempts.findFirstByExam_IdAndStudent_IdAndStatus(examId, student.getId(), AttemptStatus.IN_PROGRESS)
                .orElseThrow(() -> notFound("No hay un intento activo."));
        if (!Instant.now().isBefore(attempt.getDeadlineAt())) expire(attempt);
        return activeView(attempt);
    }

    @Transactional
    public AnswerSavedView saveAnswer(UUID attemptId, UUID questionId, SaveAnswer request) {
        access.requireStudent();
        ExamAttempt attempt = attempts.lockById(attemptId).orElseThrow(() -> notFound("No se encontró el intento."));
        verifyStudent(attempt);
        if (attempt.getStatus() != AttemptStatus.IN_PROGRESS) throw conflict("El intento ya está finalizado.");
        if (!Instant.now().isBefore(attempt.getDeadlineAt())) {
            expire(attempt);
            return new AnswerSavedView(false, attempt.getStatus().name(), attempt.getDeadlineAt());
        }
        Question question = questions.findById(questionId).orElseThrow(() -> notFound("No se encontró la pregunta."));
        if (!question.getExam().getId().equals(attempt.getExam().getId())) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "La pregunta no pertenece a este examen.");
        List<UUID> optionIds = request.optionIds() == null ? List.of() : request.optionIds();
        if (new HashSet<>(optionIds).size() != optionIds.size()) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "La selección de alternativas contiene duplicados.");
        if (question.getType() == QuestionType.ESSAY && !optionIds.isEmpty()) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Las respuestas abiertas no pueden seleccionar alternativas.");
        if (question.getType() != QuestionType.MULTIPLE_CHOICE && optionIds.size() > 1) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Seleccione como máximo una alternativa.");
        if (question.getType() != QuestionType.ESSAY && request.text() != null && !request.text().isBlank()) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Las respuestas objetivas no pueden contener texto.");
        List<AnswerOption> available = options.findByQuestion_IdOrderByPosition(questionId);
        Map<UUID, AnswerOption> byId = available.stream().collect(Collectors.toMap(AnswerOption::getId, o -> o));
        if (!byId.keySet().containsAll(optionIds)) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "La alternativa de respuesta no es válida.");
        ExamAnswer answer = answers.findByAttempt_IdAndQuestion_Id(attemptId, questionId)
                .orElseGet(() -> new ExamAnswer(attempt, question, null));
        answer.updateAnswer(request.text());
        answer = answers.saveAndFlush(answer);
        selected.deleteByAnswer_Id(answer.getId());
        ExamAnswer savedAnswer = answer;
        List<ExamAnswerOption> selectedOptions = optionIds.stream().map(id -> new ExamAnswerOption(savedAnswer, byId.get(id))).toList();
        selected.saveAll(selectedOptions);
        return new AnswerSavedView(true, attempt.getStatus().name(), attempt.getDeadlineAt());
    }

    @Transactional
    public AttemptView submit(UUID attemptId, Submit request) {
        access.requireStudent();
        ExamAttempt attempt = attempts.lockById(attemptId).orElseThrow(() -> notFound("No se encontró el intento."));
        verifyStudent(attempt);
        if (attempt.getStatus() != AttemptStatus.IN_PROGRESS) throw conflict("El intento ya está finalizado.");
        if (!Instant.now().isBefore(attempt.getDeadlineAt())) {
            expire(attempt);
            return attemptView(attempt, false);
        }
        List<Question> examQuestions = questions.findByExam_IdOrderByPosition(attempt.getExam().getId());
        Map<UUID, Answer> submitted = new HashMap<>();
        for (Answer answer : request.answers()) if (submitted.put(answer.questionId(), answer) != null)
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "La respuesta de la pregunta está duplicada.");
        if (submitted.size() != examQuestions.size() || !submitted.keySet().containsAll(examQuestions.stream().map(Question::getId).toList()))
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Responda todas las preguntas del examen.");
        for (Question question : examQuestions) persistAnswer(attempt, question, submitted.get(question.getId()));
        return complete(attempt, false);
    }

    @Transactional
    public AttemptView myAttempt(UUID attemptId) {
        access.requireStudent();
        ExamAttempt attempt = attempts.lockById(attemptId).orElseThrow(() -> notFound("No se encontró el intento."));
        verifyStudent(attempt);
        if (attempt.getStatus() == AttemptStatus.IN_PROGRESS && !Instant.now().isBefore(attempt.getDeadlineAt())) expire(attempt);
        return attemptView(attempt, false);
    }

    @Transactional(readOnly = true)
    public Page<AttemptReviewView> reviewAttempts(UUID examId, Pageable pageable) {
        Exam exam = exam(examId);
        access.manageCourse(exam.getCourse());
        Pageable safe = PageRequest.of(Math.max(0, pageable.getPageNumber()), Math.min(100, Math.max(1, pageable.getPageSize())), pageable.getSort());
        return attempts.findByExam_Id(examId, safe).map(this::reviewView);
    }

    @Transactional
    public List<AttemptView> myAttempts(UUID examId) {
        access.requireStudent();
        Exam exam = exam(examId);
        access.enrollment(exam.getCourse().getId());
        List<ExamAttempt> rows = attempts.findByStudent_IdAndExam_Id(access.actor().getId(), examId);
        for (ExamAttempt row : rows) if (row.getStatus() == AttemptStatus.IN_PROGRESS && !Instant.now().isBefore(row.getDeadlineAt())) expire(row);
        return rows.stream().map(row -> attemptView(row, false)).toList();
    }

    @Transactional
    public AttemptView grade(UUID attemptId, ManualGradeRequest request) {
        ExamAttempt attempt = attempts.lockById(attemptId).orElseThrow(() -> notFound("No se encontró el intento."));
        access.manageCourse(attempt.getExam().getCourse());
        if (attempt.getStatus() != AttemptStatus.SUBMITTED && attempt.getStatus() != AttemptStatus.EXPIRED)
            throw conflict("El intento no está pendiente de calificación manual.");
        Map<UUID, BigDecimal> scores = request.scores();
        List<ExamAnswer> rows = answers.findByAttempt_Id(attemptId);
        Set<UUID> expected = rows.stream().filter(a -> a.getQuestion().getType() == QuestionType.ESSAY && a.getAnswerText() != null && !a.getAnswerText().isBlank())
                .map(a -> a.getQuestion().getId()).collect(Collectors.toSet());
        if (scores == null || !scores.keySet().equals(expected)) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Indique una calificación para cada pregunta abierta respondida.");
        BigDecimal total = BigDecimal.ZERO;
        for (ExamAnswer answer : rows) {
            Question question = answer.getQuestion();
            BigDecimal points = answer.getAwardedPoints() == null ? BigDecimal.ZERO : answer.getAwardedPoints();
            if (question.getType() == QuestionType.ESSAY && expected.contains(question.getId())) {
                points = scores.get(question.getId());
                if (points.signum() < 0 || points.compareTo(question.getPoints()) > 0) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "La calificación supera el puntaje máximo de la pregunta.");
                answer.grade(points.compareTo(question.getPoints()) == 0, points);
            }
            total = total.add(points);
        }
        attempt.grade(total);
        grades.save(new Grade(attempt.getExam().getCourse(), attempt.getStudent(), GradeSource.EXAM, null, attempt,
                attempt.getExam().getTitle(), total, examMax(attempt.getExam()), request.feedback(), access.actor()));
        return attemptView(attempt, false);
    }

    private void persistAnswer(ExamAttempt attempt, Question question, Answer input) {
        List<UUID> ids = input.optionIds() == null ? List.of() : input.optionIds();
        if (new HashSet<>(ids).size() != ids.size()) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "La alternativa de respuesta está duplicada.");
        if (question.getType() == QuestionType.ESSAY && !ids.isEmpty()) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Las respuestas abiertas no pueden seleccionar alternativas.");
        if (question.getType() != QuestionType.MULTIPLE_CHOICE && ids.size() > 1) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Seleccione como máximo una alternativa.");
        if (question.getType() != QuestionType.ESSAY && input.text() != null && !input.text().isBlank()) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Las respuestas objetivas no pueden contener texto.");
        List<AnswerOption> all = options.findByQuestion_IdOrderByPosition(question.getId());
        Map<UUID, AnswerOption> byId = all.stream().collect(Collectors.toMap(AnswerOption::getId, o -> o));
        if (!byId.keySet().containsAll(ids)) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "La alternativa de respuesta no es válida.");
        ExamAnswer row = answers.findByAttempt_IdAndQuestion_Id(attempt.getId(), question.getId())
                .orElseGet(() -> new ExamAnswer(attempt, question, null));
        row.updateAnswer(input.text());
        row = answers.saveAndFlush(row);
        selected.deleteByAnswer_Id(row.getId());
        ExamAnswer savedAnswer = row;
        selected.saveAll(ids.stream().map(id -> new ExamAnswerOption(savedAnswer, byId.get(id))).toList());
    }

    private AttemptView complete(ExamAttempt attempt, boolean expired) {
        BigDecimal total = BigDecimal.ZERO;
        boolean manual = false;
        for (Question question : questions.findByExam_IdOrderByPosition(attempt.getExam().getId())) {
            Optional<ExamAnswer> existing = answers.findByAttempt_IdAndQuestion_Id(attempt.getId(), question.getId());
            if (question.getType() == QuestionType.ESSAY) {
                if (existing.isPresent() && existing.get().getAnswerText() != null && !existing.get().getAnswerText().isBlank()) manual = true;
                continue;
            }
            List<AnswerOption> all = options.findByQuestion_IdOrderByPosition(question.getId());
            Set<UUID> expected = all.stream().filter(AnswerOption::isCorrect).map(AnswerOption::getId).collect(Collectors.toSet());
            Set<UUID> actual = existing.map(row -> selected.findByAnswer_Id(row.getId()).stream().map(x -> x.getOption().getId()).collect(Collectors.toSet())).orElse(Set.of());
            boolean correct = expected.equals(actual) && existing.isPresent();
            BigDecimal points = correct ? question.getPoints() : BigDecimal.ZERO;
            existing.ifPresent(row -> row.grade(correct, points));
            total = total.add(points);
        }
        if (expired) attempt.expire(total); else attempt.finish(total, manual);
        if (!manual) grades.save(new Grade(attempt.getExam().getCourse(), attempt.getStudent(), GradeSource.EXAM, null, attempt,
                attempt.getExam().getTitle(), total, examMax(attempt.getExam()), null, attempt.getStudent()));
        return attemptView(attempt, false);
    }

    private void expire(ExamAttempt attempt) { complete(attempt, true); }

    private ActiveAttemptView activeView(ExamAttempt attempt) {
        List<QuestionAnswerView> rows = questionOrder(attempt).stream().map(question -> {
            Optional<ExamAnswer> answer = answers.findByAttempt_IdAndQuestion_Id(attempt.getId(), question.getId());
            List<UUID> ids = answer.map(a -> selected.findByAnswer_Id(a.getId()).stream().map(x -> x.getOption().getId()).toList()).orElse(List.of());
            List<OptionView> safeOptions = options.findByQuestion_IdOrderByPosition(question.getId()).stream().map(o -> new OptionView(o.getId(), o.getText(), o.getPosition())).toList();
            return new QuestionAnswerView(question.getId(), question.getType(), question.getPrompt(), question.getPoints(), question.getPosition(), safeOptions, answer.map(ExamAnswer::getAnswerText).orElse(null), ids);
        }).toList();
        return new ActiveAttemptView(attempt.getId(), attempt.getExam().getId(), attempt.getAttemptNumber(), attempt.getStartedAt(), attempt.getDeadlineAt(), attempt.getStatus().name(), rows);
    }

    private AttemptReviewView reviewView(ExamAttempt attempt) {
        List<ExamAnswer> rows = answers.findByAttempt_Id(attempt.getId());
        List<ReviewAnswerView> review = rows.stream().map(answer -> {
            Question q = answer.getQuestion();
            List<OptionView> chosen = selected.findByAnswer_Id(answer.getId()).stream()
                    .map(x -> new OptionView(x.getOption().getId(), x.getOption().getText(), x.getOption().getPosition())).toList();
            boolean pending = q.getType() == QuestionType.ESSAY && answer.getAnswerText() != null && !answer.getAnswerText().isBlank() && answer.getGradedAt() == null;
            return new ReviewAnswerView(q.getId(), q.getType(), q.getPrompt(), q.getPoints(), answer.getAnswerText(), chosen, answer.getAwardedPoints(), pending);
        }).toList();
        Profile student = attempt.getStudent();
        boolean pending = review.stream().anyMatch(ReviewAnswerView::pendingManual);
        return new AttemptReviewView(attempt.getId(), attempt.getExam().getId(), attempt.getAttemptNumber(), student.getId(),
                student.getFirstName() + " " + student.getLastName(), attempt.getStatus().name(), attempt.getStartedAt(),
                attempt.getDeadlineAt(), attempt.getSubmittedAt(), attempt.getScore(), pending, review);
    }

    private void verifyStudent(ExamAttempt attempt) {
        if (!attempt.getStudent().getId().equals(access.actor().getId())) throw new ResponseStatusException(HttpStatus.FORBIDDEN, "El intento pertenece a otro estudiante.");
    }
    private BigDecimal examMax(Exam exam) { return questions.findByExam_IdOrderByPosition(exam.getId()).stream().map(Question::getPoints).reduce(BigDecimal.ZERO, BigDecimal::add); }
    private void validateWindow(Instant opens, Instant closes) { if (opens != null && closes != null && !closes.isAfter(opens)) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "La hora de cierre debe ser posterior a la hora de apertura."); }
    private LearningModule moduleForCourse(UUID moduleId, Course course) {
        if (moduleId == null) return null;
        LearningModule module = modules.findById(moduleId).orElseThrow(() -> notFound("No se encontró el módulo."));
        if (!module.getCourse().getId().equals(course.getId())) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "El módulo debe pertenecer al curso.");
        return module;
    }
    private void ensureQuestionsEditable(UUID examId) { if (attempts.existsByExam_Id(examId)) throw conflict("No se pueden modificar las preguntas después de iniciar un intento."); }
    private void validateOptions(QuestionCreate request) {
        List<OptionCreate> choices = request.options() == null ? List.of() : request.options();
        if (request.type() == QuestionType.TRUE_FALSE && (choices.size() != 2 || choices.stream().map(OptionCreate::text).map(String::toLowerCase).collect(Collectors.toSet()).size() != 2)) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Las preguntas de verdadero o falso requieren dos alternativas distintas.");
        if (request.type() != QuestionType.ESSAY && choices.size() < 2) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Las preguntas objetivas requieren al menos dos alternativas.");
        if ((request.type() == QuestionType.SINGLE_CHOICE || request.type() == QuestionType.TRUE_FALSE) && choices.stream().filter(OptionCreate::correct).count() != 1) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "La pregunta requiere exactamente una alternativa correcta.");
        if (request.type() == QuestionType.MULTIPLE_CHOICE && choices.stream().noneMatch(OptionCreate::correct)) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "La pregunta requiere una alternativa correcta.");
        if (request.type() == QuestionType.ESSAY && !choices.isEmpty()) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Las preguntas abiertas no pueden tener alternativas.");
    }
    private List<AnswerOption> optionEntities(Question question, List<OptionCreate> choices) {
        return (choices == null ? List.<OptionCreate>of() : choices).stream().map(o -> new AnswerOption(question, o.text(), o.correct(), o.position())).toList();
    }
    private Exam exam(UUID id) { return exams.findById(id).orElseThrow(() -> notFound("No se encontró el examen.")); }
    private static ResponseStatusException notFound(String message) { return new ResponseStatusException(HttpStatus.NOT_FOUND, message); }
    private static ResponseStatusException conflict(String message) { return new ResponseStatusException(HttpStatus.CONFLICT, message); }
    private static ExamView view(Exam e) { return new ExamView(e.getId(), e.getCourse().getId(), e.getTitle(), e.getDescription(), e.getOpensAt(), e.getClosesAt(), e.getDurationMinutes(), e.getMaxAttempts(), e.isRandomizeQuestions(), e.getStatus().name()); }
    private QuestionView questionView(Question q) { return new QuestionView(q.getId(), q.getType(), q.getPrompt(), q.getPoints(), q.getPosition(), options.findByQuestion_IdOrderByPosition(q.getId()).stream().map(o -> new OptionView(o.getId(), o.getText(), o.getPosition())).toList()); }
    private static SolutionView solution(Question q, List<AnswerOption> opts) { return new SolutionView(q.getId(), q.getType(), q.getPrompt(), q.getPoints(), q.getPosition(), opts.stream().map(o -> new SolutionOption(o.getId(), o.getText(), o.isCorrect(), o.getPosition())).toList()); }
    private boolean pendingManual(ExamAttempt attempt) { return answers.findByAttempt_Id(attempt.getId()).stream().anyMatch(a -> a.getQuestion().getType() == QuestionType.ESSAY && a.getAnswerText() != null && !a.getAnswerText().isBlank() && a.getGradedAt() == null); }
    private AttemptView attemptView(ExamAttempt attempt, boolean withQuestions) {
        boolean released = attempt.getStatus() == AttemptStatus.GRADED || attempt.getStatus() == AttemptStatus.EXPIRED && !pendingManual(attempt);
        List<QuestionView> q = withQuestions ? questionOrder(attempt).stream().map(this::questionView).toList() : List.of();
        return new AttemptView(attempt.getId(), attempt.getExam().getId(), attempt.getAttemptNumber(), attempt.getStartedAt(), attempt.getDeadlineAt(), attempt.getSubmittedAt(), attempt.getStatus().name(), released ? attempt.getScore() : null, q);
    }

    private List<Question> questionOrder(ExamAttempt attempt) {
        List<Question> ordered = new ArrayList<>(questions.findByExam_IdOrderByPosition(attempt.getExam().getId()));
        if (attempt.getExam().isRandomizeQuestions()) {
            UUID attemptId = attempt.getId();
            Collections.shuffle(ordered, new Random(attemptId.getMostSignificantBits() ^ attemptId.getLeastSignificantBits()));
        }
        return ordered;
    }
}
