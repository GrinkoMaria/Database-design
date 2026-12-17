
INSERT INTO items (sku, item_name, category_id, price, stock)
VALUES
('N101', 'Шуруповёрт', 1, 3200.00, 3),
('N102', 'Рулетка', 3, 450.00, 6)
RETURNING sku, item_name, stock, location;
