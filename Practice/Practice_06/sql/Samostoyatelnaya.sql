-- САМОСТОЯТЕЛЬНАЯ РАБОТА!!!!!!!!!!!!!!!!!!!!!!!!!!!

-- Выведите ID открытых заявок с неизвестной оценкой.
-- Выведите уникальные статусы; отсортируйте.
-- Найдите ID заявок с контактами и приоритетом 3.
-- Выведите две самые дешёвые заявки с известной оценкой, сортировка по цене и ID.
-- Классифицируйте priority: 3 – высокий, 2 – средний, 1 – низкий.

-- 1. Выведите ID открытых заявок с неизвестной оценкой.
SELECT ticket_id
FROM p14_dql.tickets
WHERE status = 'open' AND estimate IS NULL
ORDER BY ticket_id;

-- 2. Выведите уникальные статусы; отсортируйте.
SELECT DISTINCT status
FROM p14_dql.tickets
ORDER BY status;

-- 3. Найдите ID заявок с контактами и приоритетом 3.
SELECT ticket_id
FROM p14_dql.tickets
WHERE contact IS NOT NULL AND priority = 3
ORDER BY ticket_id;

-- 4. Выведите две самые дешёвые заявки с известной оценкой, сортировка по цене и ID.
SELECT ticket_id, estimate
FROM p14_dql.tickets
WHERE estimate IS NOT NULL
ORDER BY estimate ASC, ticket_id ASC
LIMIT 2;

-- 5. Классифицируйте priority: 3 – высокий, 2 – средний, 1 – низкий.
SELECT ticket_id, priority,
       CASE priority
           WHEN 3 THEN 'высокий'
           WHEN 2 THEN 'средний'
           WHEN 1 THEN 'низкий'
       END AS priority_label
FROM p14_dql.tickets
ORDER BY ticket_id;