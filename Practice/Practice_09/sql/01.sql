CREATE SCHEMA adv17;

SET search_path TO adv17, pg_catalog;

CREATE TABLE customers (
    customer_id integer PRIMARY KEY,
    full_name text NOT NULL
);

CREATE TABLE products (
    product_id integer PRIMARY KEY,
    title text NOT NULL,
    price numeric(10,2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE orders (
    order_id integer PRIMARY KEY,
    customer_id integer NOT NULL REFERENCES customers(customer_id),
    order_date date NOT NULL,
    status text NOT NULL CHECK (status IN ('paid','cancelled','pending'))
);

CREATE TABLE order_items (
    order_id integer REFERENCES orders(order_id),
    product_id integer REFERENCES products(product_id),
    quantity integer NOT NULL CHECK (quantity > 0),
    sale_price numeric(10,2) NOT NULL CHECK (sale_price >= 0),
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO customers VALUES
    (1,'Анна'), (2,'Борис'), (3,'Вера'),
    (4,'Глеб'), (5,'Дина');

INSERT INTO products VALUES
    (10,'Ноутбук',50000), (20,'Мышь',1500),
    (30,'Клавиатура',3000), (40,'Монитор',12000),
    (50,'USB-хаб',2000);

INSERT INTO orders VALUES
    (101,1,'2026-12-01','paid'),
    (102,1,'2026-12-03','paid'),
    (103,2,'2026-12-03','paid'),
    (104,3,'2026-12-04','paid'),
    (105,3,'2026-12-05','cancelled'),
    (106,4,'2026-12-05','pending'),
    (107,2,'2026-12-06','paid');

INSERT INTO order_items VALUES
    (101,10,1,50000), (101,20,2,1500),
    (102,30,1,3000), (103,20,1,1400),
    (103,30,1,3000), (104,40,1,12000),
    (105,50,1,1900), (106,20,1,1500),
    (107,30,1,3000), (107,20,1,1400);


