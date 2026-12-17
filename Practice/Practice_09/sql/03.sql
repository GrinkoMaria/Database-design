SELECT DISTINCT customer_id FROM orders
WHERE status = 'paid' AND order_date <= '2026-12-03'
UNION
SELECT DISTINCT customer_id FROM orders
WHERE status = 'paid' AND order_date >= '2026-12-04'
ORDER BY customer_id;

-- UNION Объединение с удаление повторов
-- UNION ALL Объединение с сохранением повторов
-- INTERSECT Общие строки двух наборов
-- EXCEPT Строки первого набора, отсутствующие во втором

-- Общие табличные выражения:

-- CTE (Common Table Expression)

WITH имя_cte_1 AS (
    -- Шаг 1: первый вспомогательный запрос
    SELECT ...
),
имя_cte_2 AS (
    -- Шаг 2: второй запрос (может уже читать данные из имя_cte_1)
    SELECT ... FROM имя_cte_1
)
-- Финальный основной запрос
--Если не работает можно например так:

SELECT * FROM ???_cte_1;  -- <--
SELECT ...
FROM имя_cte_2;


WITH paid_totals AS (
    SELECT o.order_id, o.customer_id,
           SUM(oi.quantity * oi.sale_price) AS total
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'paid'
    GROUP BY o.order_id, o.customer_id
)
SELECT order_id, total
FROM paid_totals
WHERE total > (SELECT AVG(total) FROM paid_totals)
ORDER BY order_id;

