
BEGIN;

-- Проверяем количество записей
SELECT count(*) AS incoming_count
FROM incoming;

-- Очищаем таблицу импорта
TRUNCATE TABLE incoming;

-- Проверяем результат
SELECT count(*) AS incoming_count
FROM incoming;

-- Завершаем транзакцию
COMMIT;
