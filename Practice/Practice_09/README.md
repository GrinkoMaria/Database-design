# Практика 09: Подзапросы, множественные операции и CTE

## О работе

Практическая работа по дисциплине «Основы проектирования баз данных».  
В работе разбираются подзапросы (`IN`, `EXISTS`, `NOT EXISTS`, скалярные подзапросы), операции над множествами (`UNION`) и общие табличные выражения (`CTE` — `WITH`) на примере учебной базы данных интернет-магазина.

Все SQL-скрипты написаны для PostgreSQL и могут быть выполнены через **Query Tool** в pgAdmin 4 или через `psql`.

## Структура папки

```text
Practice_09/
├── sql/
│   ├── 01.sql          # Подготовка базы: схема adv17, таблицы, данные
│   ├── 02.sql          # Подзапросы (AVG, IN, EXISTS, NOT EXISTS, FROM)
│   ├── 03.sql          # UNION, заметки о CTE, первый CTE
│   └── 04.sql          # Два CTE: customer_totals и average_spend
├── screenshots/
│   ├── 02_01.png       # Результат 1-го запроса из 02.sql
│   ├── 02_02.png       # Результат 2-го запроса из 02.sql
│   ├── 02_03.png       # Результат 3-го запроса из 02.sql
│   ├── 02_04.png       # Результат 4-го запроса из 02.sql
│   ├── 03_01.png       # Результат UNION
│   ├── 03_02.png       # Результат CTE из 03.sql
│   └── 04_01.png       # Результат итогового CTE
└── README.md
```

## Исходные данные

Схема `adv17` состоит из четырёх таблиц:

- `customers` — клиенты (5 записей: Анна, Борис, Вера, Глеб, Дина);
- `products` — товары (5 записей: ноутбук, мышь, клавиатура, монитор, USB-хаб);
- `orders` — заказы (7 записей, статусы `paid`, `cancelled`, `pending`);
- `order_items` — позиции заказов (10 записей).

```sql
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
```

## Задание 2. Подзапросы

### Запрос 1: товары дороже средней цены (скалярный подзапрос)

```sql
SELECT product_id, title, price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY product_id;
```

Ожидаемый результат:

| product_id | title | price |
|---|---|---|
| 10 | Ноутбук | 50000.00 |
| 40 | Монитор | 12000.00 |

![Результат запроса 1](screenshots/02_01.png)

### Запрос 2: клиенты с оплаченными заказами через `IN`

```sql
SELECT customer_id, full_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id FROM orders WHERE status = 'paid'
)
ORDER BY customer_id;
```

Ожидаемый результат:

| customer_id | full_name |
|---|---|
| 1 | Анна |
| 2 | Борис |
| 3 | Вера |

![Результат запроса 2](screenshots/02_02.png)

### Запрос 3: те же клиенты через `EXISTS`

```sql
SELECT c.customer_id, c.full_name
FROM customers c
WHERE EXISTS (
    SELECT 1 FROM orders o
    WHERE o.customer_id = c.customer_id
      AND o.status = 'paid'
)
ORDER BY c.customer_id;
```

Ожидаемый результат: те же клиенты (Анна, Борис, Вера). `EXISTS` часто эффективнее `IN` для больших таблиц, так как останавливается на первой найденной строке.

![Результат запроса 3](screenshots/02_03.png)

### Запрос 4: клиенты без оплаченных заказов через `NOT EXISTS`

```sql
SELECT c.customer_id, c.full_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1 FROM orders o
    WHERE o.customer_id = c.customer_id
      AND o.status = 'paid'
)
ORDER BY c.customer_id;
```

Ожидаемый результат:

| customer_id | full_name |
|---|---|
| 4 | Глеб |
| 5 | Дина |

![Результат запроса 4](screenshots/02_04.png)

### Запрос 5: средний чек оплаченных заказов (подзапрос в `FROM`)

```sql
SELECT AVG(t.order_total) AS avg_order_check
FROM (
    SELECT o.order_id,
           SUM(oi.quantity * oi.sale_price) AS order_total
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'paid'
    GROUP BY o.order_id
) AS t;
```

Ожидаемый результат:

| avg_order_check |
|---|
| 26800.000000000000 |

Подзапрос в `FROM` (производная таблица) сначала считает сумму каждого оплаченного заказа, а внешний запрос усредняет эти суммы.

## Задание 3. `UNION` и знакомство с CTE

### Запрос 1: клиенты, покупавшие до и после заданной даты (`UNION`)

```sql
SELECT DISTINCT customer_id FROM orders
WHERE status = 'paid' AND order_date <= '2026-12-03'
UNION
SELECT DISTINCT customer_id FROM orders
WHERE status = 'paid' AND order_date >= '2026-12-04'
ORDER BY customer_id;
```

Ожидаемый результат:

| customer_id |
|---|
| 1 |
| 2 |
| 3 |

`UNION` объединяет результаты двух запросов и убирает дубликаты. `UNION ALL` сохраняет повторы, `INTERSECT` — общие строки, `EXCEPT` — строки первого набора, которых нет во втором.

![Результат UNION](screenshots/03_01.png)

### Запрос 2: оплаченные заказы дороже среднего через CTE

```sql
WITH paid_totals AS (
    SELECT o.order_id, o.customer_id,
           SUM(oi.quantity * oi.sale_price) AS total
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'paid'
    GROUP BY o.order_id, o.customer_id
)
SELECT order_id, total
FROM paid_totals
WHERE total > (SELECT AVG(total) FROM paid_totals)
ORDER BY order_id;
```

Ожидаемый результат:

| order_id | total |
|---|---|
| 101 | 53000.00 |
| 104 | 12000.00 |

CTE (Common Table Expression) — это именованный временный результат, описанный через `WITH`. Его можно использовать в основном запросе как обычную таблицу. CTE делает сложные запросы читаемее и позволяет ссылаться на промежуточный результат несколько раз (в отличие от подзапроса в `FROM`, который пришлось бы дублировать).

![Результат CTE из 03.sql](screenshots/03_02.png)

## Задание 4. Два CTE: клиенты выше среднего по тратам

```sql
WITH customer_totals AS (
    -- Шаг 1: считаем, сколько всего денег принёс каждый платящий клиент
    SELECT o.customer_id,
           SUM(oi.quantity * oi.sale_price) AS total_spent
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'paid'
    GROUP BY o.customer_id
),
average_spend AS (
    -- Шаг 2: считаем среднее по результатам Шага 1
    SELECT AVG(total_spent) AS avg_val
    FROM customer_totals
)
-- Шаг 3: соединяем с именами клиентов и фильтруем по порогу из Шага 2
SELECT c.customer_id,
       c.full_name,
       ct.total_spent
FROM customer_totals ct
JOIN customers c ON c.customer_id = ct.customer_id
CROSS JOIN average_spend av
WHERE ct.total_spent > av.avg_val
ORDER BY ct.total_spent DESC;
```

Ожидаемый результат:

| customer_id | full_name | total_spent |
|---|---|---|
| 1 | Анна | 56000.00 |
| 2 | Борис | 8800.00 |

Пояснение:

- `customer_totals` считает сумму покупок каждого клиента по оплаченным заказам.
- `average_spend` вычисляет среднее по этим суммам (одна строка).
- Финальный `SELECT` соединяет суммы с именами и оставляет только тех, кто потратил больше среднего.
- `CROSS JOIN` здесь используется намеренно: он умножает каждую строку на одну строку среднего, чтобы порог был доступен в `WHERE`.

![Результат итогового CTE](screenshots/04_01.png)

## Итоговая проверка

Запустить все скрипты по порядку и сверить результаты со скриншотами:

| Файл | Что проверяем |
|---|---|
| 02.sql | Подзапросы: средняя цена, IN, EXISTS, NOT EXISTS, средний чек |
| 03.sql | UNION, CTE paid_totals |
| 04.sql | Два CTE: customer_totals + average_spend |

## Примечания

- Все скрипты выполняются в схеме `adv17`.
- Перед запуском накопительных операций убедитесь, что данные восстановлены в исходном состоянии.
- Для повторного выполнения `01.sql` используйте новую пустую схему или удалите старую.