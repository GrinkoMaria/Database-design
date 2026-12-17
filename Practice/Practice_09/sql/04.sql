WITH customer_totals AS (
    -- Шаг 1: считаем, сколько всего денег принёс каждый платящий клиент
    SELECT o.customer_id,
           SUM(oi.quantity * oi.sale_price) AS total_spent
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'paid'
    GROUP BY o.customer_id
),
average_spend AS (
    -- Шаг 2: считаем среднее по результатам Шага 1
    SELECT AVG(total_spent) AS avg_val
    FROM customer_totals
)
-- Шаг 3: соединяем с именами клиентов и фильтруем по порогу из Шага 2
SELECT c.customer_id,
       c.full_name,
       ct.total_spent
FROM customer_totals ct
JOIN customers c ON c.customer_id = ct.customer_id
CROSS JOIN average_spend av
WHERE ct.total_spent > av.avg_val
ORDER BY ct.total_spent DESC;