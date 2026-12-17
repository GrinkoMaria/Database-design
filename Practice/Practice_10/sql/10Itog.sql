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