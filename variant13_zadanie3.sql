USE Kofeynya13_ShubinaDasha;

-- ОЧИСТКА
DROP TRIGGER IF EXISTS trg_deduct_ingredients;
DROP TRIGGER IF EXISTS trg_add_loyalty_points;
DROP VIEW IF EXISTS v_barista_orders;
DROP VIEW IF EXISTS v_top_drinks_monthly;
DROP VIEW IF EXISTS v_barista_revenue;

-- ТРИГГЕР 1: Списывание ингредиентов со склада
-- Срабатывает на каждую позицию заказа.
-- Расход из рецепта пересчитывается на размер:
-- коэффициент = volume_ml / 200 (200 мл — базовый размер S)

DELIMITER //
CREATE TRIGGER trg_deduct_ingredients
AFTER INSERT ON Order_Items
FOR EACH ROW
BEGIN
    DECLARE v_done INT DEFAULT FALSE;
    DECLARE v_ing  INT;
    DECLARE v_req  DECIMAL(10,2);
    DECLARE v_coef DECIMAL(6,2);

    DECLARE cur CURSOR FOR
        SELECT ri.ingredient_id, ri.quantity_required
        FROM Recipe_Ingredients ri
        WHERE ri.drink_id = NEW.drink_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    SELECT s.volume_ml / 200.0 INTO v_coef
    FROM Sizes s
    WHERE s.size_id = NEW.size_id;

    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_ing, v_req;
        IF v_done THEN
            LEAVE read_loop;
        END IF;
        UPDATE Ingredients
        SET stock_quantity = stock_quantity - v_req * v_coef * NEW.quantity
        WHERE ingredient_id = v_ing;
    END LOOP;
    CLOSE cur;
END //
DELIMITER ;

-- ТРИГГЕР 2: Начисление бонусов (за каждые 10 чашек +1 балл)
-- Считает ВСЕ чашки клиента за всё время
DELIMITER //
CREATE TRIGGER trg_add_loyalty_points
AFTER INSERT ON Order_Items
FOR EACH ROW
BEGIN
    DECLARE v_client INT;
    DECLARE v_old    INT;
    DECLARE v_new    INT;

    SELECT o.client_id INTO v_client
    FROM Orders o
    WHERE o.order_id = NEW.order_id;

    SELECT COALESCE(SUM(oi.quantity), 0) INTO v_old
    FROM Order_Items oi
    JOIN Orders o ON o.order_id = oi.order_id
    WHERE o.client_id = v_client
      AND oi.item_id <> NEW.item_id;

    SET v_new = v_old + NEW.quantity;

    IF FLOOR(v_new / 10) > FLOOR(v_old / 10) THEN
        UPDATE Clients
        SET loyalty_points = loyalty_points + (FLOOR(v_new/10) - FLOOR(v_old/10))
        WHERE client_id = v_client;
    END IF;
END //
DELIMITER ;

-- VIEW 1: Маскировка (заказ ТЗ: «бариста не видит закупочные цены»)
-- Бариста видит: заказ, клиента по имени, напиток, размер, цену продажи.
-- НЕ видит: purchase_price, остатки склада, себестоимость.
-- Телефон клиента дополнительно замаскирован.
CREATE VIEW v_barista_orders AS
SELECT
    o.order_id,
    o.order_date,
    CONCAT(c.last_name, ' ', c.first_name)       AS client_name,
    CONCAT(LEFT(c.phone, 4), '-***-**')          AS masked_phone,
    CONCAT(b.last_name, ' ', b.first_name)       AS barista_name,
    d.drink_name,
    s.size_name,
    m.modifier_name,
    oi.quantity,
    oi.price_at_moment
FROM Orders o
JOIN Clients  c ON c.client_id  = o.client_id
JOIN Baristas b ON b.barista_id = o.barista_id
JOIN Order_Items oi ON oi.order_id = o.order_id
JOIN Drinks d ON d.drink_id = oi.drink_id
JOIN Sizes  s ON s.size_id  = oi.size_id
LEFT JOIN Modifiers m ON m.modifier_id = oi.modifier_id;


-- VIEW 2: Отчёт «Топ-5 напитков за месяц»
-- Диапазон дат вместо MONTH() — чтобы работал индекс idx_orders_date
CREATE VIEW v_top_drinks_monthly AS
SELECT
    d.drink_name,
    SUM(oi.quantity)                    AS total_sold,
    SUM(oi.quantity * oi.price_at_moment) AS revenue
FROM Order_Items oi
JOIN Orders o ON o.order_id = oi.order_id
JOIN Drinks d ON d.drink_id = oi.drink_id
WHERE o.order_date >= DATE_FORMAT(CURRENT_DATE(), '%Y-%m-01')
  AND o.order_date <  DATE_FORMAT(CURRENT_DATE() + INTERVAL 1 MONTH, '%Y-%m-01')
GROUP BY d.drink_name
ORDER BY total_sold DESC
LIMIT 5;

-- VIEW 3: Отчёт «Выручка по бариста за месяц»
CREATE VIEW v_barista_revenue AS
SELECT
    b.barista_id,
    CONCAT(b.last_name, ' ', b.first_name) AS barista_name,
    COUNT(o.order_id)                      AS orders_count,
    SUM(o.total_amount)                    AS revenue
FROM Orders o
JOIN Baristas b ON b.barista_id = o.barista_id
WHERE o.order_date >= DATE_FORMAT(CURRENT_DATE(), '%Y-%m-01')
  AND o.order_date <  DATE_FORMAT(CURRENT_DATE() + INTERVAL 1 MONTH, '%Y-%m-01')
GROUP BY b.barista_id, barista_name
ORDER BY revenue DESC;

-- ДЕМОНСТРАЦИЯ: 10 чашка у Иванова (было 9)
-- Ожидаемый результат: loyalty_points = 1, кофе на складе 9676

INSERT INTO Order_Items (order_id, drink_id, size_id, modifier_id, quantity, price_at_moment)
VALUES (4, 3, 1, NULL, 1, 150.00);

UPDATE Orders
SET total_amount = total_amount + 150.00
WHERE order_id = 4;

-- ПРОВЕРКИ 

SELECT last_name, loyalty_points FROM Clients;
-- Иванов 1, Петрова 0, Смирнова 0

SELECT ingredient_name, stock_quantity FROM Ingredients;
-- Кофе 9676.00, Молоко 17475.00, Сироп 3000.00, Кокос 5000.00

SELECT * FROM v_top_drinks_monthly;
-- Капучино 5 / 1180.00, Американо 3 / 570.00, Латте 2 / 500.00, Раф 1 / 280.00

SELECT * FROM v_barista_revenue;
-- Петрова Анна 1800.00, Сидорова Мария 880.00

SELECT * FROM v_barista_orders;
-- телефон вида +790-***-**, закупочных цен нет