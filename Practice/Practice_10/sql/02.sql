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