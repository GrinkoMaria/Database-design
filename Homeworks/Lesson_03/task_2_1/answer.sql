SELECT
    s.name AS student_name,
    e.course_id,
    e.status
FROM students AS s
INNER JOIN enrollments AS e
    ON s.id = e.student_id
ORDER BY s.id, e.id;