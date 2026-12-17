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