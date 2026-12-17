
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
