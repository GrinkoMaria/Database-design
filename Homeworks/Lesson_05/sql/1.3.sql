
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
