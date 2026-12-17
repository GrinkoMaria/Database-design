
CREATE SCHEMA exam17;
SET search_path TO exam17, pg_catalog;
CREATE TABLE students (
 student_id integer PRIMARY KEY,
 full_name text NOT NULL,
 email text UNIQUE
);
CREATE TABLE courses (
 course_id integer PRIMARY KEY,
 title text NOT NULL,
 price numeric(10,2) NOT NULL CHECK (price >= 0),
 is_active boolean NOT NULL DEFAULT true
);
CREATE TABLE enrollments (
 enrollment_id integer PRIMARY KEY,
 student_id integer NOT NULL REFERENCES students(student_id),
 course_id integer NOT NULL REFERENCES courses(course_id),
 enrolled_at date NOT NULL,
 status text NOT NULL CHECK (status IN
('active','cancelled','completed')),
 fee numeric(10,2) NOT NULL CHECK (fee >= 0),
 UNIQUE (student_id, course_id)
);
INSERT INTO students VALUES
 (1,'Анна','anna@example.test'), (2,'Борис',NULL),
 (3,'Вера','vera@example.test'), (4,'Глеб',NULL),
 (5,'Дина','dina@example.test');
INSERT INTO courses VALUES
 (10,'SQL',3000,true), (20,'Python',4000,true),
 (30,'Web',2500,true), (40,'Архив',1000,false),
 (50,'Git',2000,true);
INSERT INTO enrollments VALUES
 (101,1,10,'2026-12-01','active',2800),
 (102,1,20,'2026-12-02','active',4000),
 (103,2,10,'2026-12-02','active',3000),
 (104,2,30,'2026-12-03','cancelled',2500),
 (105,3,20,'2026-12-03','active',3800),
 (106,3,30,'2026-12-04','active',2500),
 (107,4,40,'2026-12-04','completed',1000),
 (108,4,10,'2026-12-05','cancelled',2900);


SET search_path TO exam17, pg_catalog;

--2

CREATE TABLE IF NOT EXISTS payments (
    payment_id integer PRIMARY KEY,
    enrollment_id integer NOT NULL
        REFERENCES enrollments(enrollment_id),
    amount numeric(10,2) NOT NULL
        CHECK (amount > 0),
    method text NOT NULL DEFAULT 'card'
        CHECK (method IN ('card', 'cash'))
);


-- 2.2

ALTER TABLE courses
ADD COLUMN IF NOT EXISTS seats integer NOT NULL DEFAULT 20
CHECK (seats > 0);


-- Проверка 

SELECT course_id, title, seats
FROM courses
ORDER BY course_id;


-- Отрицательный тест


BEGIN;

INSERT INTO payments
(payment_id, enrollment_id, amount, method)
VALUES
(9999, 101, -100, 'card');

ROLLBACK;


-- 3.1. 

INSERT INTO payments
(payment_id, enrollment_id, amount, method)
VALUES
(1001, 101, 1000, 'card'),
(1002, 105, 2000, 'cash'),
(1003, 106, 500, 'card')
RETURNING payment_id, amount;


-- 3.2. 

SELECT *
FROM payments
WHERE payment_id = 1001;


-- Увеличение суммы платежа

UPDATE payments
SET amount = amount + 500
WHERE payment_id = 1001;


-- 3.3.

INSERT INTO payments
(payment_id, enrollment_id, amount, method)
VALUES
(1002, 105, 2300, 'cash')
ON CONFLICT (payment_id)
DO UPDATE SET
amount = EXCLUDED.amount;


-- 3.4.

SELECT *
FROM payments
WHERE payment_id = 1003;


-- Удаление платежа

DELETE FROM payments
WHERE payment_id = 1003;


-- Итоговая проверка платежей

SELECT *
FROM payments
ORDER BY payment_id;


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


---- 5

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


----

--- 8

-- Исходное значение

SELECT enrollment_id, fee
FROM enrollments
WHERE enrollment_id = 101;


-- Начало транзакции

BEGIN;


-- Изменение стоимости

UPDATE enrollments
SET fee = 1.00
WHERE enrollment_id = 101;


-- Проверка нового значения

SELECT enrollment_id, fee
FROM enrollments
WHERE enrollment_id = 101;


-- Отмена изменений

ROLLBACK;


-- Проверка после отката

SELECT enrollment_id, fee
FROM enrollments
WHERE enrollment_id = 101;


---- 9
BEGIN;


CREATE ROLE exam17_reader_2026 NOLOGIN;

--

GRANT USAGE ON SCHEMA exam17
TO exam17_reader_2026;

-- 

GRANT SELECT ON TABLE exam17.courses
TO exam17_reader_2026;


-- Проверка 

SELECT
    has_schema_privilege(
        'exam17_reader_2026',
        'exam17',
        'USAGE'
    ) AS schema_usage,

    has_table_privilege(
        'exam17_reader_2026',
        'exam17.courses',
        'SELECT'
    ) AS can_select,

    has_table_privilege(
        'exam17_reader_2026',
        'exam17.courses',
        'UPDATE'
    ) AS can_update;


-- Отзыв разрешения SELECT

REVOKE SELECT ON TABLE exam17.courses
FROM exam17_reader_2026;


-- Повторная проверка

SELECT
    has_table_privilege(
        'exam17_reader_2026',
        'exam17.courses',
        'SELECT'
    ) AS can_select;


-- Отмена эксперимента

ROLLBACK;


-- ИТОГОВАЯ ПРОВЕРКА

-- Количество студентов

SELECT COUNT(*) AS students_count
FROM students;


-- Количество курсов

SELECT COUNT(*) AS courses_count
FROM courses;


-- Количество записей

SELECT COUNT(*) AS enrollments_count
FROM enrollments;


-- Количество платежей

SELECT COUNT(*) AS payments_count
FROM payments;


-- Сумма активных записей

SELECT SUM(fee) AS active_fee_total
FROM enrollments
WHERE status = 'active';


-- Проверка записи 101

SELECT enrollment_id, fee
FROM enrollments
WHERE enrollment_id = 101;


-- Проверка платежей

SELECT *
FROM payments
ORDER BY payment_id;


-- Проверка представления

SELECT *
FROM student_active_totals
ORDER BY student_id;
