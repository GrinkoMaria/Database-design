
-- Предварительный просмотр
SELECT
    i.sku,
    i.price AS old_price,
    i.price * 1.10 AS new_price
FROM items i
JOIN categories c
ON i.category_id = c.category_id
WHERE c.title = 'Инструменты';

-- Изменяем цены
UPDATE items AS i
SET price = i.price * 1.10
FROM categories AS c
WHERE i.category_id = c.category_id
AND c.title = 'Инструменты'
RETURNING i.sku, i.price;
