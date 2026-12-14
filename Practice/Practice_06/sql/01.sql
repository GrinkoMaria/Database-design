CREATE SCHEMA p14_dql;
CREATE TABLE p14_dql.tickets (
    ticket_id integer PRIMARY KEY,
    title text NOT NULL,
    category text NOT NULL,
    status text NOT NULL,
    priority integer NOT NULL CHECK (priority BETWEEN 1 AND 3),
    estimate numeric(10,2),
    opened_on date NOT NULL,
    contact text
);

INSERT INTO p14_dql.tickets VALUES
(1, 'Замена экрана', 'Ремонт', 'open', 
    3, 5000, '2026-12-01', '70001'),
(2, 'Диагностика ПК', 'Диагностика', 'closed', 
    1, 1200, '2026-12-02', NULL),
(3, 'Ремонт клавиатуры', 'Ремонт', 'open', 
    2, NULL, '2026-12-03', '70003'),
(4, 'Настройка сети', 'Настройка', 'in_progress', 
    3, 2500, '2026-12-04', '70004'),
(5, 'Диагностика ноутбука', 'Диагностика', 'open', 
    2, 0, '2026-12-05', NULL),
(6, 'Замена кабеля', 'Ремонт', 'closed', 
    1, 800, '2026-12-06', '70006'),
(7, 'Настройка ПО', 'Настройка', 'open', 
    2, 2500, '2026-12-07', '70007'),
(8, 'Чистка ПК', 'Ремонт', 'closed', 
    2, NULL, '2026-12-08', NULL);


SELECT ticket_id, title, estimate * 1.10 AS estimate_with_fee
FROM p14_dql.tickets
ORDER BY ticket_id;

SELECT DISTINCT category
FROM p14_dql.tickets
ORDER BY category;


SELECT ticket_id, title
FROM p14_dql.tickets
WHERE status = 'open' AND (priority >= 2 OR estimate = 0)
ORDER BY ticket_id;


SELECT ticket_id, title
FROM p14_dql.tickets
WHERE opened_on BETWEEN '2026-12-02' AND '2026-12-07'
  AND category IN ('Ремонт', 'Настройка')
  AND title ILIKE '%а%'
ORDER BY ticket_id;


SELECT ticket_id, estimate,
       COALESCE(estimate, 0) AS estimate_display,
       COALESCE(contact, 'Не указан') AS contact_display,
       NULLIF(estimate, 0) AS nonzero_estimate
FROM p14_dql.tickets;



SELECT ticket_id,
       CASE
           WHEN estimate IS NULL THEN 'Не оценена'
           WHEN estimate = 0 THEN 'Бесплатно'
           WHEN estimate >= 3000 THEN 'Дорого'
           ELSE 'Обычная'
       END AS price_group
FROM p14_dql.tickets
ORDER BY ticket_id;

SELECT ticket_id, estimate
FROM p14_dql.tickets
ORDER BY estimate DESC NULLS LAST, ticket_id --ASC\DESC
LIMIT 3 OFFSET 1;


-- FROM/JOIN, затем WHERE, GROUP BY, HAVING, SELECT, DISTINCT, ORDER BY и LIMIT/OFFSET.


