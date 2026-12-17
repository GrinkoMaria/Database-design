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