INSERT INTO p13_shop.categories VALUES
    (1, 'Электроника'), (2, 'Аксессуары');

INSERT INTO p13_shop.suppliers VALUES
    (1, 'ТехноОпт', 'tech@example.test'),
    (2, 'Опт-Сервис', 'opt@example.test');

INSERT INTO p13_shop.products
    (category_id, supplier_id, sku, title, price, stock_quantity, is_active)
VALUES
    (1, 1, 'M001', 'Мышь', 1500, 20, true),
    (1, 1, 'K001', 'Клавиатура', 3000, 15, true),
    (2, 2, 'C001', 'Кабель', 500, 0, true),
    (1, 1, 'H001', 'Наушники', 4000, 0, true),
    (2, 2, 'P001', 'Коврик', 900, 4, false);


	INSERT INTO p13_shop.deliveries
    (product_id, quantity, purchase_price, delivered_at)
SELECT product_id, 5, 2500, DATE '2026-12-01'
FROM p13_shop.products WHERE sku = 'H001';

INSERT INTO p13_shop.deliveries
    (product_id, quantity, purchase_price, delivered_at)
SELECT product_id, 20, 1000, DATE '2026-12-01'
FROM p13_shop.products WHERE sku = 'M001';




INSERT INTO p13_shop.products
    (category_id, supplier_id, sku, title, price, stock_quantity)
VALUES
    (1, 1, 'W001', 'Веб-камера', 2200, 8),
    (2, 2, 'A001', 'Переходник', 700, 0)
RETURNING product_id, sku, is_active;


CREATE TABLE p13_shop.import_products (
    sku text PRIMARY KEY,
    title text NOT NULL,
    price numeric(10,2) NOT NULL CHECK (price >= 0),
    quantity integer NOT NULL CHECK (quantity >= 0)
);

INSERT INTO p13_shop.import_products VALUES
    ('D001', 'Док-станция', 800, 12),
    ('S001', 'Подставка', 1200, 5);


INSERT INTO p13_shop.products
    (category_id, supplier_id, sku, title, price, stock_quantity)
SELECT 2, 2, sku, title, price, quantity
FROM p13_shop.import_products
RETURNING sku, price, stock_quantity;




UPDATE p13_shop.products
SET price = price * 1.10
WHERE category_id = 1
RETURNING sku, price;



UPDATE p13_shop.products AS p
SET is_active = false
FROM p13_shop.categories AS c
WHERE p.category_id = c.category_id
  AND c.title = 'Аксессуары'
  AND p.stock_quantity = 0
RETURNING p.sku, p.is_active;






BEGIN;

DELETE FROM p13_shop.products AS p
USING p13_shop.categories AS c
WHERE p.category_id = c.category_id
  AND c.title = 'Аксессуары'
  AND p.stock_quantity = 0
  AND p.is_active = false
RETURNING p.sku, p.title;

COMMIT;