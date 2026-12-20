# Домашняя работа №12–13: Миграция структуры и обработка данных в PostgreSQL

## О работе

Этот раздел содержит выполнение домашней работы №12–13 по дисциплине «Основы проектирования баз данных». Цель работы — провести безопасную миграцию структуры складского каталога (изменение столбцов, добавление ограничений) и выполнить полный цикл обработки данных с использованием `INSERT`, `UPDATE`, `DELETE`, `ON CONFLICT`, `UPSERT` и транзакций.

Все SQL-скрипты написаны для PostgreSQL и могут быть выполнены через pgAdmin 4 или консольный клиент `psql`. Перед выполнением накопительных операций (`UPDATE`, `UPSERT`) рекомендуется восстановить исходное состояние таблиц в новой пустой схеме.

## Структура папки

```text
Lesson_05/
├── screenshots/
│   ├── 00.png          # Исходное состояние таблиц
│   ├── 1.1.png         # Результат задания 1.1
│   ├── 1.2.png         # Результат задания 1.2
│   ├── 1.3.png         # Результат задания 1.3
│   ├── 2.1.png         # Результат задания 2.1
│   ├── 2.2.png         # Результат задания 2.2
│   ├── 2.3.png         # Результат задания 2.3
│   ├── 2.4.png         # Результат задания 2.4
│   ├── 2.5.png         # Результат задания 2.5
│   ├── 2.6.png         # Результат задания 2.6
│   ├── 2.7.png         # Результат задания 2.7
│   └── Itog.png        # Итоговая проверка
├── sql/
│   ├── 00.sql          # Исходные таблицы и данные
│   ├── 1.1.sql         # Миграция: добавление location и UNIQUE(sku)
│   ├── 1.2.sql         # Миграция: преобразование price_text в numeric
│   ├── 1.3.sql         # Миграция: ограничения статуса и цены
│   ├── 2.1.sql         # Добавление двух новых товаров
│   ├── 2.2.sql         # Перенос каталога поставщика (INSERT ... SELECT)
│   ├── 2.3.sql         # Повышение цен на 10% для категории «Инструменты»
│   ├── 2.4.sql         # Удаление выведенных расходников
│   ├── 2.5.sql         # Пропуск повторного артикула (ON CONFLICT DO NOTHING)
│   ├── 2.6.sql         # UPSERT: обновление остатков
│   ├── 2.7.sql         # Очистка incoming в транзакции
│   └── Itog.sql        # Итоговые проверочные выборки
└── README.md           # Этот файл
```

## Исходные таблицы и данные

### Схема таблиц

```sql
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
```

### Исходные данные

- `categories`: 3 категории (Инструменты, Расходники, Оснастка).
- `items`: 6 товаров (A101, B202, C303, D404, E505, F606).
- `incoming`: 2 записи импорта (I901, I902).

### Скриншот исходного состояния

![Исходное состояние таблиц](screenshots/00.png)

## Блок 1. Миграция структуры

### Задание 1.1 — Добавляем место хранения

Цель: добавить обязательный столбец `location` со значением по умолчанию `'Склад'`, заполнить старые записи и добавить уникальность артикула `sku`.

```sql
-- 1. Добавляем столбец
ALTER TABLE items
ADD COLUMN location text;

-- 2. Устанавливаем значение по умолчанию
ALTER TABLE items
ALTER COLUMN location SET DEFAULT 'Склад';

-- 3. Заполняем старые записи
UPDATE items
SET location = 'Склад'
WHERE location IS NULL;

-- 4. Запрещаем NULL
ALTER TABLE items
ALTER COLUMN location SET NOT NULL;

-- 5. Добавляем уникальность артикула
ALTER TABLE items
ADD CONSTRAINT items_sku_uk UNIQUE (sku);

-- Проверка
SELECT sku, location FROM items ORDER BY sku;
```

Ожидаемый результат: 6 товаров, у каждого `location = 'Склад'`.

![Результат задания 1.1](screenshots/1.1.png)

### Задание 1.2 — Переводим цену в числовой тип

Цель: исправить некорректное значение `'уточнить'` у товара C303, преобразовать `price_text` в `numeric(10,2)`, переименовать столбцы `price_text → price` и `title → item_name`.

```sql
-- 1. Находим неправильную цену
SELECT sku, price_text
FROM items
WHERE price_text = 'уточнить';

-- 2. Исправляем цену
UPDATE items
SET price_text = '3100.50'
WHERE sku = 'C303'
AND price_text = 'уточнить';

-- 3. Меняем тип на numeric
ALTER TABLE items
ALTER COLUMN price_text TYPE numeric(10,2)
USING price_text::numeric(10,2);

-- 4. Переименовываем столбцы
ALTER TABLE items
RENAME COLUMN price_text TO price;

ALTER TABLE items
RENAME COLUMN title TO item_name;

-- Проверка
SELECT sku, item_name, price
FROM items
ORDER BY sku;
```

Ожидаемый результат: цена C303 = `3100.50`, тип столбца `price` — `numeric(10,2)`.

![Результат задания 1.2](screenshots/1.2.png)

### Задание 1.3 — Вводим ограничения статуса и цены

Цель: добавить `CHECK (price >= 0)`, добавить `CHECK` для статуса с `NOT VALID`, исправить старые значения `unknown → paused`, затем валидировать ограничение.

```sql
-- 1. Ограничение цены
ALTER TABLE items
ADD CONSTRAINT items_price_ck
CHECK (price >= 0);

-- 2. Ограничение статуса
ALTER TABLE items
ADD CONSTRAINT items_status_ck
CHECK (status IN ('active', 'paused', 'retired'))
NOT VALID;

-- 3. Исправляем старый статус
UPDATE items
SET status = 'paused'
WHERE status = 'unknown';

-- 4. Проверяем ограничение
ALTER TABLE items
VALIDATE CONSTRAINT items_status_ck;

-- Проверка
SELECT sku, status
FROM items
ORDER BY sku;
```

Ожидаемый результат: C303 получает статус `paused`, оба ограничения добавлены и валидированы.

![Результат задания 1.3](screenshots/1.3.png)

## Блок 2. Обработка данных

### Задание 2.1 — Добавляем два новых товара

```sql
INSERT INTO items (sku, item_name, category_id, price, stock)
VALUES
('N101', 'Шуруповёрт', 1, 3200.00, 3),
('N102', 'Рулетка', 3, 450.00, 6)
RETURNING sku, item_name, stock, location;
```

Ожидаемый результат: добавлены 2 товара, всего 8 товаров. `RETURNING` показывает новые записи.

![Результат задания 2.1](screenshots/2.1.png)

### Задание 2.2 — Переносим каталог поставщика

Цель: перенести все строки из `incoming` в `items` с помощью `INSERT INTO ... SELECT`.

```sql
INSERT INTO items (sku, item_name, category_id, price, stock)
SELECT sku, item_name, category_id, price, stock
FROM incoming
RETURNING sku, price, stock;

-- Проверяем обе таблицы
SELECT * FROM items ORDER BY sku;
SELECT * FROM incoming ORDER BY sku;
```

Ожидаемый результат: в `items` теперь 10 товаров, `incoming` по-прежнему содержит 2 записи.

![Результат задания 2.2](screenshots/2.2.png)

### Задание 2.3 — Повышаем цены на 10%

Цель: для всех товаров категории «Инструменты» повысить цену на 10%.

```sql
-- Предварительный просмотр
SELECT
    i.sku,
    i.price AS old_price,
    i.price * 1.10 AS new_price
FROM items i
JOIN categories c
ON i.category_id = c.category_id
WHERE c.title = 'Инструменты';

-- Изменяем цены
UPDATE items AS i
SET price = i.price * 1.10
FROM categories AS c
WHERE i.category_id = c.category_id
AND c.title = 'Инструменты'
RETURNING i.sku, i.price;
```

Ожидаемый результат: A101 — `2640.00`, B202 — `350.00` (без изменений).

![Результат задания 2.3](screenshots/2.3.png)

### Задание 2.4 — Удаляем выведенные расходники

Цель: удалить только товары категории «Расходники» с `stock = 0` и `status = 'retired'`.

```sql
-- Предварительная проверка
SELECT i.sku, i.item_name, i.stock, i.status
FROM items i
JOIN categories c
ON i.category_id = c.category_id
WHERE c.title = 'Расходники'
AND i.stock = 0
AND i.status = 'retired';

-- Удаление
DELETE FROM items AS i
USING categories AS c
WHERE i.category_id = c.category_id
AND c.title = 'Расходники'
AND i.stock = 0
AND i.status = 'retired'
RETURNING i.sku, i.item_name;
```

Ожидаемый результат: удалён E505, D404 сохранён. В каталоге 9 товаров.

![Результат задания 2.4](screenshots/2.4.png)

### Задание 2.5 — Пропускаем повторный артикул

Цель: вставить B202 (уже существует) и N103 (новый) с `ON CONFLICT DO NOTHING`.

```sql
INSERT INTO items (sku, item_name, category_id, price, stock)
VALUES
('B202', 'Свёрла', 2, 999.00, 99),
('N103', 'Шестигранник', 3, 220.00, 5)
ON CONFLICT (sku) DO NOTHING
RETURNING sku, stock;

-- Проверка
SELECT sku, price, stock
FROM items
WHERE sku IN ('B202', 'N103')
ORDER BY sku;
```

Ожидаемый результат: B202 остаётся без изменений, N103 добавляется. Всего 10 товаров.

![Результат задания 2.5](screenshots/2.5.png)

### Задание 2.6 — UPSERT: обновляем остатки

Цель: для существующего A101 увеличить остаток на 4 (сохранив цену и другие поля), новый N104 добавить с остатком 2.

```sql
INSERT INTO items AS i
(sku, item_name, category_id, price, stock)
VALUES
('A101', 'Дрель', 1, 1000.00, 4),
('N104', 'Молоток', 1, 850.00, 2)
ON CONFLICT (sku) DO UPDATE
SET stock = i.stock + EXCLUDED.stock
RETURNING sku, price, stock;
```

Ожидаемый результат: A101 — остаток 9 (цена сохранена), N104 — остаток 2. Всего 11 товаров.

![Результат задания 2.6](screenshots/2.6.png)

### Задание 2.7 — Очищаем таблицу incoming

Цель: в транзакции очистить только `incoming`, сохранив `items` и `categories`.

```sql
BEGIN;

SELECT count(*) AS incoming_count
FROM incoming;

TRUNCATE TABLE incoming;

SELECT count(*) AS incoming_count
FROM incoming;

COMMIT;
```

Ожидаемый результат: `incoming_count = 0`, остальные таблицы сохранены.

![Результат задания 2.7](screenshots/2.7.png)

## Итоговая проверка

```sql
SELECT
    count(*) AS item_count,
    sum(stock) AS total_stock,
    sum(price * stock) AS stock_value
FROM items;

SELECT count(*) AS incoming_count FROM incoming;
SELECT count(*) AS category_count FROM categories;
SELECT * FROM items ORDER BY sku;
```

Ожидаемые итоговые показатели:

| Показатель | Значение |
|---|---|
| Товары | 11 |
| Общий остаток | 60 |
| Стоимость остатков | 54 101,10 ₽ |
| Строки incoming | 0 |
| Категории | 3 |

![Итоговая проверка](screenshots/Itog.png)

## Важные замечания

- Исходный SQL выполняется только один раз.
- Задания выполняются строго по порядку.
- Не запускать повторно задания 2.3 и 2.6 без восстановления исходного состояния (накопительные операции).
- При ошибке внутри транзакции выполнить `ROLLBACK`.
- Все команды сохранены в `sql/answer.sql` (по файлам на каждое задание).