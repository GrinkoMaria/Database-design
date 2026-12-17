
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
