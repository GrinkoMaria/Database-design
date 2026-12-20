-- 4а. 

SELECT
    course_id,
    title,
    price,
    CASE
        WHEN price >= 3000 THEN 'high'
        ELSE 'standard'
    END AS price_band
FROM courses
WHERE is_active = true
AND price BETWEEN 2000 AND 4000
ORDER BY price DESC, course_id ASC;


-- 4б.

SELECT
    student_id,
    full_name,
    COALESCE(email, 'нет') AS contact
FROM students
WHERE email IS NULL
OR full_name LIKE 'В%'
ORDER BY student_id;