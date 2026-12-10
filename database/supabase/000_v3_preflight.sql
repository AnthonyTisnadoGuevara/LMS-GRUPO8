-- Ejecute estas consultas de solo lectura antes de aplicar V3 a una base con datos.
-- Cada consulta debe devolver cero filas. Si hay resultados, concilie los registros antes de migrar.
SELECT m.id AS material_id, m.course_id, m.module_id, c.course_id AS module_course_id
FROM materials m JOIN modules c ON c.id = m.module_id
WHERE m.course_id <> c.course_id;

SELECT m.id AS material_id, m.module_id, m.lesson_id, l.module_id AS lesson_module_id
FROM materials m JOIN lessons l ON l.id = m.lesson_id
WHERE m.module_id IS DISTINCT FROM l.module_id;

SELECT a.id AS assignment_id, a.course_id, a.module_id, m.course_id AS module_course_id
FROM assignments a JOIN modules m ON m.id = a.module_id
WHERE a.course_id <> m.course_id;

SELECT e.id AS exam_id, e.course_id, e.module_id, m.course_id AS module_course_id
FROM exams e JOIN modules m ON m.id = e.module_id
WHERE e.course_id <> m.course_id;

SELECT answer.id AS answer_id, answer.attempt_id, attempt.exam_id AS attempt_exam_id,
       answer.question_id, question.exam_id AS question_exam_id
FROM exam_answers answer
JOIN exam_attempts attempt ON attempt.id = answer.attempt_id
JOIN questions question ON question.id = answer.question_id
WHERE attempt.exam_id <> question.exam_id;
