
CREATE TABLE categories (
    category_id integer PRIMARY KEY,
    title text NOT NULL UNIQUE
);

CREATE TABLE items (
    item_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sku text NOT NULL,
    title text NOT NULL,
    category_id integer NOT NULL REFERENCES categories(category_id),
    price_text text NOT NULL,
    stock integer NOT NULL DEFAULT 0 CHECK (stock >= 0),
    status text NOT NULL DEFAULT 'active',
    legacy_note text
);

CREATE TABLE incoming (
    sku text PRIMARY KEY,
    item_name text NOT NULL,
    category_id integer NOT NULL REFERENCES categories(category_id),
    price numeric(10,2) NOT NULL CHECK (price >= 0),
    stock integer NOT NULL CHECK (stock >= 0)
);

INSERT INTO categories (category_id, title) VALUES
(1, 'Инструменты'),
(2, 'Расходники'),
(3, 'Оснастка');

INSERT INTO items
(sku, title, category_id, price_text, stock, status, legacy_note)
VALUES
('A101', 'Дрель', 1, '2400.00', 5, 'active', 'A'),
('B202', 'Свёрла', 2, '350', 12, 'active', 'B'),
('C303', 'Шлифмашина', 1, 'уточнить', 2, 'unknown', 'C'),
('D404', 'Насадка', 3, '600', 0, 'retired', 'D'),
('E505', 'Диск', 2, '120', 0, 'retired', NULL),
('F606', 'Перчатки', 2, '80', 8, 'active', 'F');

INSERT INTO incoming
(sku, item_name, category_id, price, stock)
VALUES
('I901', 'Кисть', 2, 180.00, 9),
('I902', 'Бита', 3, 250.00, 4);

SELECT * FROM items ORDER BY sku;
SELECT * FROM incoming ORDER BY sku;
