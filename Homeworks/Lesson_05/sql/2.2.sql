
INSERT INTO items (sku, item_name, category_id, price, stock)
SELECT sku, item_name, category_id, price, stock
FROM incoming
RETURNING sku, price, stock;

-- Проверяем обе таблицы
SELECT * FROM items ORDER BY sku;
SELECT * FROM incoming ORDER BY sku;
