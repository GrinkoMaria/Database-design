SELECT
    s.student_id,
    s.full_name,
    e.enrollment_id,
    c.title AS course_title,
    e.status
FROM students s
LEFT JOIN enrollments e
ON s.student_id = e.student_id
LEFT JOIN courses c
ON e.course_id = c.course_id
ORDER BY
    s.student_id,
    e.enrollment_id NULLS LAST;
