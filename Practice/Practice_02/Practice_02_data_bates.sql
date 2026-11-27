DROP SCHEMA IF EXISTS nf_practice CASCADE;

CREATE SCHEMA nf_practice;

SET search_path TO nf_practice;


CREATE TABLE raw_orders (
    order_id integer PRIMARY KEY,
    order_date date NOT NULL,
    customer_id integer NOT NULL,
    customer_name text NOT NULL,
    customer_phone text,
    items text NOT NULL
);

INSERT INTO raw_orders VALUES
(2001, '2026-11-20', 11, 'Анна', '70000000011',
 '201|Монитор|1|18000;202|Кабель|2|400'),

(2002, '2026-11-21', 11, 'Анна', '70000000011',
 '202|Кабель|1|350;203|Наушники|1|2500'),

(2003, '2026-11-21', 12, 'Борис', NULL,
 '201|Монитор|2|17500'),

(2004, '2026-11-22', 13, 'Вера', '70000000013',
 '203|Наушники|2|2400');


CREATE TABLE order_lines_1nf (
    order_id integer NOT NULL,
    order_date date NOT NULL,
    customer_id integer NOT NULL,
    customer_name text NOT NULL,
    customer_phone text,
    product_id integer NOT NULL,
    product_title text NOT NULL,
    quantity integer NOT NULL,
    sale_unit_price numeric(10,2) NOT NULL,

    CONSTRAINT order_lines_1nf_pk
        PRIMARY KEY (order_id, product_id),

    CONSTRAINT order_lines_1nf_qty_ck
        CHECK (quantity > 0),

    CONSTRAINT order_lines_1nf_price_ck
        CHECK (sale_unit_price >= 0)
);

INSERT INTO order_lines_1nf (
    order_id, order_date, customer_id, customer_name,
    customer_phone, product_id, product_title,
    quantity, sale_unit_price
)
SELECT
    r.order_id,
    r.order_date,
    r.customer_id,
    r.customer_name,
    r.customer_phone,
    split_part(parts.item, '|', 1)::integer,
    split_part(parts.item, '|', 2),
    split_part(parts.item, '|', 3)::integer,
    split_part(parts.item, '|', 4)::numeric(10,2)
FROM raw_orders AS r
CROSS JOIN LATERAL
    string_to_table(r.items, ';') AS parts(item);

CREATE TABLE products_2nf (
    product_id integer PRIMARY KEY,
    product_title text NOT NULL
);

INSERT INTO products_2nf
SELECT DISTINCT product_id, product_title
FROM order_lines_1nf;


CREATE TABLE orders_2nf (
    order_id integer PRIMARY KEY,
    order_date date NOT NULL,
    customer_id integer NOT NULL,
    customer_name text NOT NULL,
    customer_phone text
);

INSERT INTO orders_2nf
SELECT DISTINCT
    order_id,
    order_date,
    customer_id,
    customer_name,
    customer_phone
FROM order_lines_1nf;


CREATE TABLE order_items_2nf (
    order_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity integer NOT NULL,
    sale_unit_price numeric(10,2) NOT NULL,

    CONSTRAINT order_items_2nf_pk
        PRIMARY KEY (order_id, product_id),

    CONSTRAINT order_items_2nf_order_fk
        FOREIGN KEY (order_id)
        REFERENCES orders_2nf(order_id),

    CONSTRAINT order_items_2nf_product_fk
        FOREIGN KEY (product_id)
        REFERENCES products_2nf(product_id),

    CONSTRAINT order_items_2nf_qty_ck
        CHECK (quantity > 0),

    CONSTRAINT order_items_2nf_price_ck
        CHECK (sale_unit_price >= 0)
);

INSERT INTO order_items_2nf
SELECT
    order_id,
    product_id,
    quantity,
    sale_unit_price
FROM order_lines_1nf;


CREATE TABLE customers_3nf (
    customer_id integer PRIMARY KEY,
    customer_name text NOT NULL,
    customer_phone text
);

INSERT INTO customers_3nf
SELECT DISTINCT
    customer_id,
    customer_name,
    customer_phone
FROM orders_2nf;


CREATE TABLE orders_3nf (
    order_id integer PRIMARY KEY,
    order_date date NOT NULL,
    customer_id integer NOT NULL,

    CONSTRAINT orders_3nf_customer_fk
        FOREIGN KEY (customer_id)
        REFERENCES customers_3nf(customer_id)
);

INSERT INTO orders_3nf
SELECT DISTINCT
    order_id,
    order_date,
    customer_id
FROM orders_2nf;


CREATE TABLE products_3nf (
    product_id integer PRIMARY KEY,
    product_title text NOT NULL
);

INSERT INTO products_3nf
SELECT product_id, product_title
FROM products_2nf;


CREATE TABLE order_items_3nf (
    order_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity integer NOT NULL,
    sale_unit_price numeric(10,2) NOT NULL,

    CONSTRAINT order_items_3nf_pk
        PRIMARY KEY (order_id, product_id),

    CONSTRAINT order_items_3nf_order_fk
        FOREIGN KEY (order_id)
        REFERENCES orders_3nf(order_id),

    CONSTRAINT order_items_3nf_product_fk
        FOREIGN KEY (product_id)
        REFERENCES products_3nf(product_id),

    CONSTRAINT order_items_3nf_qty_ck
        CHECK (quantity > 0),

    CONSTRAINT order_items_3nf_price_ck
        CHECK (sale_unit_price >= 0)
);

INSERT INTO order_items_3nf
SELECT
    order_id,
    product_id,
    quantity,
    sale_unit_price
FROM order_items_2nf;

SELECT 'raw_orders' AS table_name, COUNT(*) AS row_count
FROM raw_orders

UNION ALL

SELECT 'order_lines_1nf', COUNT(*)
FROM order_lines_1nf

UNION ALL

SELECT 'products_2nf', COUNT(*)
FROM products_2nf

UNION ALL

SELECT 'orders_2nf', COUNT(*)
FROM orders_2nf

UNION ALL

SELECT 'order_items_2nf', COUNT(*)
FROM order_items_2nf

UNION ALL

SELECT 'customers_3nf', COUNT(*)
FROM customers_3nf

UNION ALL

SELECT 'orders_3nf', COUNT(*)
FROM orders_3nf

UNION ALL

SELECT 'products_3nf', COUNT(*)
FROM products_3nf

UNION ALL

SELECT 'order_items_3nf', COUNT(*)
FROM order_items_3nf;


SELECT
    o.order_id,
    c.customer_name,
    p.product_title,
    oi.quantity,
    (oi.sale_unit_price * 100)::bigint AS price_cents,
    (oi.sale_unit_price * oi.quantity * 100)::bigint
        AS total_cents
FROM orders_3nf AS o
JOIN customers_3nf AS c
    ON o.customer_id = c.customer_id
JOIN order_items_3nf AS oi
    ON o.order_id = oi.order_id
JOIN products_3nf AS p
    ON oi.product_id = p.product_id
ORDER BY o.order_id, oi.product_id;
