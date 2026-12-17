SELECT product_id, title, price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY product_id;

SELECT customer_id, full_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id FROM orders WHERE status = 'paid'
)
ORDER BY customer_id;

SELECT c.customer_id, c.full_name
FROM customers c
WHERE EXISTS (
    SELECT 1 FROM orders o
    WHERE o.customer_id = c.customer_id
      AND o.status = 'paid'
)
ORDER BY c.customer_id;

SELECT c.customer_id, c.full_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1 FROM orders o
    WHERE o.customer_id = c.customer_id
      AND o.status = 'paid'
)
ORDER BY c.customer_id;

SELECT AVG(t.order_total) AS avg_order_check
FROM (
    SELECT o.order_id,
           SUM(oi.quantity * oi.sale_price) AS order_total
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'paid'
    GROUP BY o.order_id
) AS t;