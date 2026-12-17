USE Kofeynya13_ShubinaDasha;

-- ШАГ 1. «БЫЛО» — состояние схемы до миграции
-- ----------------------------------------------------------------------------------
-- SELECT COLUMN_NAME FROM information_schema.COLUMNS
-- WHERE TABLE_SCHEMA = 'Kofeynya13_ShubinaDasha'
--   AND TABLE_NAME = 'Ingredients';
-- Было: ingredient_id, ingredient_name, unit_type,
--       stock_quantity, purchase_price, supplier_id

-- Себестоимость «было» (чистый расход по рецепту, без потерь, базовый размер):
SELECT d.drink_name,
       ROUND(SUM(i.purchase_price * ri.quantity_required), 2) AS cost_before
FROM Drinks d
JOIN Recipe_Ingredients ri ON ri.drink_id = d.drink_id
JOIN Ingredients i ON i.ingredient_id = ri.ingredient_id
GROUP BY d.drink_id, d.drink_name;
-- Ожидаем: Капучино 21.90, Латте 24.90, Американо 9.90, Раф 21.90

-- ШАГ 2. МИГРАЦИЯ (защита от повторного запуска)

-- Добавляем процент производственных потерь (проливы кофя ...)
SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = 'Kofeynya13_ShubinaDasha'
      AND TABLE_NAME   = 'Ingredients'
      AND COLUMN_NAME  = 'waste_percent'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Ingredients ADD COLUMN waste_percent DECIMAL(5,2) NOT NULL DEFAULT 0.00 AFTER purchase_price',
    'SELECT ''waste_percent уже существует, пропускаем'''
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- Заполняем потери по факту: кофе мелется и часть остаётся в холдере,
-- молоко взбивается с остатком в питчере
UPDATE Ingredients SET waste_percent = 5.00 WHERE ingredient_name = 'Кофе в зёрнах';
UPDATE Ingredients SET waste_percent = 3.00 WHERE ingredient_name = 'Молоко';
-- Сиропы и кокосовое молоко: 0 (остаются по умолчанию)

-- ШАГ 3. «СТАЛО» — новый view себестоимости
-- Учитывает: размер (коэффициент volume_ml/200) и потери (waste_percent)
DROP VIEW IF EXISTS v_drink_cost_price;
CREATE VIEW v_drink_cost_price AS
SELECT
    d.drink_id,
    d.drink_name,
    s.size_name,
    ROUND(SUM(i.purchase_price * ri.quantity_required
              * (s.volume_ml / 200.0) * (1 + i.waste_percent / 100)), 2) AS cost_price,
    dp.price AS sale_price,
    ROUND(dp.price - SUM(i.purchase_price * ri.quantity_required
              * (s.volume_ml / 200.0) * (1 + i.waste_percent / 100)), 2) AS margin
FROM Drinks d
JOIN Recipe_Ingredients ri ON ri.drink_id = d.drink_id
JOIN Ingredients i ON i.ingredient_id = ri.ingredient_id
JOIN Sizes s
JOIN Drink_Prices dp ON dp.drink_id = d.drink_id AND dp.size_id = s.size_id
GROUP BY d.drink_id, d.drink_name, s.size_id, s.size_name, dp.price;

-- Проверка результата:
SELECT * FROM v_drink_cost_price ORDER BY drink_name, size_name;
-- Ожидаем (12 строк):
-- Капучино S: cost 22.76, sale 180.00, margin 157.24
-- Капучино M: cost 34.13, sale 220.00, margin 185.87
-- Капучино L: cost 45.51, sale 260.00, margin 214.49
-- Латте S:    cost 25.85, sale 200.00, margin 174.15
-- Латте M:    cost 38.77, sale 250.00, margin 211.23
-- Латте L:    cost 51.69, sale 290.00, margin 238.31
-- Американо S: cost 10.40, sale 150.00, margin 139.60
-- Американо M: cost 15.59, sale 180.00, margin 164.41
-- Американо L: cost 20.79, sale 210.00, margin 189.21
-- Раф S:      cost 22.76, sale 240.00, margin 217.24
-- Раф M:      cost 34.13, sale 280.00, margin 245.87
-- Раф L:      cost 45.51, sale 320.00, margin 274.49