
INSERT INTO items AS i
(sku, item_name, category_id, price, stock)
VALUES
('A101', 'Дрель', 1, 1000.00, 4),
('N104', 'Молоток', 1, 850.00, 2)
ON CONFLICT (sku) DO UPDATE
SET stock = i.stock + EXCLUDED.stock
RETURNING sku, price, stock;
