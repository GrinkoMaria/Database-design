
-- Проверяем количество товаров и остатки
SELECT
    count(*) AS item_count,
    sum(stock) AS total_stock,
    sum(price * stock) AS stock_value
FROM items;

-- Проверяем импорт
SELECT count(*) AS incoming_count
FROM incoming;

-- Проверяем категории
SELECT count(*) AS category_count
FROM categories;

-- Выводим весь каталог
SELECT *
FROM items
ORDER BY sku;
