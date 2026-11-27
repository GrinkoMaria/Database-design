-- ДЗ к паре 6. Подготовка выполняется один раз в учебной базе.
-- При повторном подключении выполните только SET search_path.
CREATE SCHEMA hw06;
SET search_path TO hw06;

CREATE TABLE raw_deliveries (
    delivery_id integer PRIMARY KEY,
    delivery_date date NOT NULL,
    supplier_id integer NOT NULL,
    supplier_name text NOT NULL,
    supplier_phone text,
    items text NOT NULL
);

CREATE TABLE delivery_lines_1nf (
    delivery_id integer NOT NULL,
    delivery_date date NOT NULL,
    supplier_id integer NOT NULL,
    supplier_name text NOT NULL,
    supplier_phone text,
    product_id integer NOT NULL,
    product_title text NOT NULL,
    quantity integer NOT NULL CHECK (quantity > 0),
    unit_price numeric(10, 2) NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (delivery_id, product_id)
);

-- Формат позиции: product_id|product_title|quantity|unit_price
-- Разделитель позиций: ;
-- Имена и контакты вымышлены.
INSERT INTO raw_deliveries
    (delivery_id, delivery_date, supplier_id,
     supplier_name, supplier_phone, items)
VALUES
    (5001, '2026-11-16', 1, 'Север', '70000000001',
     '201|Тетрадь|10|45.50;202|Ручка|20|30.00'),
    (5002, '2026-11-17', 2, 'Вектор', '70000000002',
     '201|Тетрадь|5|44.00;203|Папка|8|120.00'),
    (5003, '2026-11-18', 1, 'Север', '70000000001',
     '202|Ручка|12|29.50');

SELECT * FROM raw_deliveries ORDER BY delivery_id;
SELECT * FROM delivery_lines_1nf;

-- Далее самостоятельно напишите перенос INSERT INTO ... SELECT.
-- Используйте string_to_table, split_part, CROSS JOIN LATERAL.
-- Команды и проверки сохраните в hw06.sql.


-- Автоматический перенос данных в первую нормальную форму

SET search_path TO hw06;

-- 1. Автоматический перенос позиций в таблицу delivery_lines_1nf

INSERT INTO delivery_lines_1nf (
    delivery_id,
    delivery_date,
    supplier_id,
    supplier_name,
    supplier_phone,
    product_id,
    product_title,
    quantity,
    unit_price
)
SELECT
    r.delivery_id,
    r.delivery_date,
    r.supplier_id,
    r.supplier_name,
    r.supplier_phone,
    split_part(p.item, '|', 1)::integer,
    split_part(p.item, '|', 2),
    split_part(p.item, '|', 3)::integer,
    split_part(p.item, '|', 4)::numeric(10, 2)
FROM raw_deliveries AS r
CROSS JOIN LATERAL
    string_to_table(r.items, ';') AS p(item);



SELECT
    delivery_id,
    product_id,
    product_title,
    quantity,
    unit_price
FROM delivery_lines_1nf
ORDER BY delivery_id, product_id;



SELECT
    delivery_id,
    product_id,
    product_title,
    quantity,
    unit_price
FROM delivery_lines_1nf
WHERE product_id = 201
ORDER BY delivery_id;


-- 4. Ответы на вопросы:
--
-- Одна строка целевой таблицы описывает один товар
-- в одном поступлении.
--
-- Первичный ключ состоит из delivery_id и product_id,
-- потому что один товар может встречаться в разных
-- поступлениях, но в одном поступлении он встречается
-- только один раз.
--
-- Список позиций разворачивает функция string_to_table.
-- Она разделяет исходный список по символу ';'
-- и превращает каждую позицию в отдельную строку.
--
-- Функция split_part извлекает отдельные поля,
-- а приведение типов преобразует номер товара и
-- количество в integer, цену — в numeric(10, 2).

SELECT
    delivery_id,
    product_id,
    product_title,
    quantity,
    unit_price
FROM delivery_lines_1nf
ORDER BY delivery_id, product_id;

-- Проектный шаг:
-- В таблице заказов поле со списком товаров
-- можно заменить отдельной таблицей позиций заказа.
-- Каждая строка такой таблицы будет описывать
-- один товар в конкретном заказе.