---- 6

-- 6а

SELECT
    c.course_id,
    c.title,
    COUNT(e.enrollment_id) AS active_count,
    COALESCE(SUM(e.fee), 0) AS active_total
FROM courses c
LEFT JOIN enrollments e
ON c.course_id = e.course_id
AND e.status = 'active'
GROUP BY
    c.course_id,
    c.title
ORDER BY c.course_id;


-- 6б

SELECT
    c.course_id,
    c.title,
    COUNT(e.enrollment_id) AS active_count
FROM courses c
JOIN enrollments e
ON c.course_id = e.course_id
WHERE e.status = 'active'
GROUP BY
    c.course_id,
    c.title
HAVING COUNT(e.enrollment_id) >= 2
ORDER BY c.course_id;
