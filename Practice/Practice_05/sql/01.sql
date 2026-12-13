CREATE SCHEMA p13_shop;
CREATE TABLE p13_shop.categories (
    category_id integer PRIMARY KEY,
    title text NOT NULL UNIQUE
);

CREATE TABLE p13_shop.suppliers (
    supplier_id integer PRIMARY KEY,
    name text NOT NULL UNIQUE,
    email text NOT NULL UNIQUE
);

CREATE TABLE p13_shop.products (
    product_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_id integer NOT NULL REFERENCES p13_shop.categories,
    supplier_id integer NOT NULL REFERENCES p13_shop.suppliers,
    sku text NOT NULL UNIQUE,
    title text NOT NULL,
    price numeric(10,2) NOT NULL CHECK (price >= 0),
    stock_quantity integer NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    is_active boolean NOT NULL DEFAULT true
);

CREATE TABLE p13_shop.deliveries (
    delivery_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id integer NOT NULL REFERENCES p13_shop.products,
    quantity integer NOT NULL CHECK (quantity > 0),
    purchase_price numeric(10,2) NOT NULL CHECK (purchase_price >= 0),
    delivered_at date NOT NULL DEFAULT CURRENT_DATE
);