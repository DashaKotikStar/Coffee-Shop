-- =============================================
-- ВАРИАНТ 13: КОФЕЙНЯ
-- Файл: variant13_test_data.sql -- тестовые данные
-- Запускать ПОСЛЕ variant13_zadanie2.sql
-- Скрипт повторяемый: можно запускать много раз
-- =============================================

USE Kofeynya13_ShubinaDasha;

-- =============================================
-- ОЧИСТКА (в обратном порядке связей)
-- =============================================
DELETE FROM Order_Items;
DELETE FROM Orders;
DELETE FROM Shifts;
DELETE FROM Recipe_Ingredients;
DELETE FROM Drink_Prices;
DELETE FROM Modifiers;
DELETE FROM Ingredients;
DELETE FROM Suppliers;
DELETE FROM Drinks;
DELETE FROM Sizes;
DELETE FROM Baristas;
DELETE FROM Clients;

-- Сброс счётчиков, чтобы ID были предсказуемыми
ALTER TABLE Order_Items AUTO_INCREMENT = 1;
ALTER TABLE Orders AUTO_INCREMENT = 1;
ALTER TABLE Shifts AUTO_INCREMENT = 1;
ALTER TABLE Recipe_Ingredients AUTO_INCREMENT = 1;
ALTER TABLE Drink_Prices AUTO_INCREMENT = 1;
ALTER TABLE Modifiers AUTO_INCREMENT = 1;
ALTER TABLE Ingredients AUTO_INCREMENT = 1;
ALTER TABLE Suppliers AUTO_INCREMENT = 1;
ALTER TABLE Drinks AUTO_INCREMENT = 1;
ALTER TABLE Sizes AUTO_INCREMENT = 1;
ALTER TABLE Baristas AUTO_INCREMENT = 1;
ALTER TABLE Clients AUTO_INCREMENT = 1;

-- =============================================
-- СПРАВОЧНИКИ
-- =============================================

-- Размеры: базовый S = 200 мл (от него считается коэффициент в триггере)
INSERT INTO Sizes (size_name, volume_ml) VALUES
('S', 200), ('M', 300), ('L', 400);

-- Поставщики
INSERT INTO Suppliers (supplier_name, contact_phone, contact_email) VALUES
('КофеБин ООO', '+79001002030', 'zakaz@coffeebean.ru'),
('Молочная Ферма', '+79004005060', 'opt@molferma.ru');

-- Ингредиенты (склад)
INSERT INTO Ingredients (ingredient_name, unit_type, stock_quantity, purchase_price, supplier_id) VALUES
('Кофе в зёрнах',  'гр', 10000.00, 0.55, 1),
('Молоко',         'мл', 20000.00, 0.06, 2),
('Сироп карамель', 'мл',  3000.00, 0.90, 1),
('Кокосовое молоко','мл', 5000.00, 0.12, 2);

-- Напитки (меню)
INSERT INTO Drinks (drink_name, description, is_active) VALUES
('Капучино',  'Эспрессо и молочная пена', 1),
('Латте',     'Много молока, мягкий вкус', 1),
('Американо', 'Эспрессо с водой', 1),
('Раф',       'Сливочный напиток на молоке', 1);

-- Модификаторы
INSERT INTO Modifiers (modifier_name, price_add, is_active) VALUES
('Сироп карамель', 50.00, 1),
('Кокосовое молоко', 40.00, 1);

-- Цены по размерам (капучино: S=180, M=220, L=260 и т.д.)
INSERT INTO Drink_Prices (drink_id, size_id, price, valid_from) VALUES
(1, 1, 180.00, '2026-12-01'), (1, 2, 220.00, '2026-12-01'), (1, 3, 260.00, '2026-12-01'),
(2, 1, 200.00, '2026-12-01'), (2, 2, 250.00, '2026-12-01'), (2, 3, 290.00, '2026-12-01'),
(3, 1, 150.00, '2026-12-01'), (3, 2, 180.00, '2026-12-01'), (3, 3, 210.00, '2026-12-01'),
(4, 1, 240.00, '2026-12-01'), (4, 2, 280.00, '2026-12-01'), (4, 3, 320.00, '2026-12-01');

-- Рецепты (расход на базовый размер S = 200 мл)
INSERT INTO Recipe_Ingredients (drink_id, ingredient_id, quantity_required) VALUES
(1, 1, 18.00),   -- Капучино: 18 г кофе
(1, 2, 200.00),  -- Капучино: 200 мл молока
(2, 1, 18.00),   -- Латте: 18 г кофе
(2, 2, 250.00),  -- Латте: 250 мл молока
(3, 1, 18.00),   -- Американо: 18 г кофе
(4, 1, 18.00),   -- Раф: 18 г кофе
(4, 2, 200.00);  -- Раф: 200 мл молока

-- Бариста
INSERT INTO Baristas (last_name, first_name, middle_name, phone, hire_date) VALUES
('Петрова',  'Анна',  'Сергеевна', '+79001112233', '2025-03-01'),
('Сидорова', 'Мария', 'Ивановна',  '+79004445566', '2025-09-15');

-- Клиенты
INSERT INTO Clients (last_name, first_name, middle_name, phone, email, loyalty_points) VALUES
('Иванов',  'Иван',   'Иванович',  '+79005556677', 'ivan@mail.ru',   0),
('Петрова', 'Мария',  'Сергеевна', '+79006667788', 'maria@mail.ru',  0),
('Смирнова','Ольга',  'Викторовна','+79007778899', NULL,             0);

-- =============================================
-- ТРАНЗАКЦИИ
-- =============================================

-- Смены (обе в декабре, чтобы отчёт «за месяц» увидел данные)
INSERT INTO Shifts (barista_id, shift_date, start_time, end_time, cash_open, cash_close) VALUES
(1, '2026-12-10', '08:00:00', '16:00:00', 5000.00, NULL),
(2, '2026-12-10', '16:00:00', '22:00:00', 5000.00, NULL);

-- Заказы
-- price_at_moment включает доплату за модификатор (напр. латте S 200 + карамель 50 = 250)
INSERT INTO Orders (client_id, barista_id, shift_id, order_date, total_amount, payment_type, bonus_used) VALUES
(1, 1, 1, '2026-12-10 09:15:00', 890.00, 'cash', 0),   -- заказ 1
(1, 1, 1, '2026-12-10 11:40:00', 910.00, 'card', 0),   -- заказ 2
(2, 2, 2, '2026-12-10 17:20:00', 580.00, 'cash', 0),   -- заказ 3
(1, 2, 2, '2026-12-10 19:05:00', 150.00, 'card', 0);   -- заказ 4

-- Позиции заказов
INSERT INTO Order_Items (order_id, drink_id, size_id, modifier_id, quantity, price_at_moment) VALUES
(1, 1, 2, NULL, 1, 220.00),  -- капучино M
(1, 2, 1, 1,    1, 250.00),  -- латте S + карамель (200+50)
(1, 3, 3, NULL, 2, 210.00),  -- американо L x2
(2, 1, 2, NULL, 3, 220.00),  -- капучино M x3
(2, 2, 2, NULL, 1, 250.00),  -- латте M
(3, 4, 2, NULL, 1, 280.00),  -- раф M
(3, 1, 3, 2,    1, 300.00),  -- капучино L + кокос. молоко (260+40)
(4, 3, 1, NULL, 1, 150.00);  -- американо S

-- =============================================
-- ПРОВЕРКА (ожидаемые результаты)
-- =============================================
SELECT COUNT(*) AS clients  FROM Clients;   -- 3
SELECT COUNT(*) AS orders   FROM Orders;    -- 4
SELECT COUNT(*) AS items    FROM Order_Items; -- 8

-- Чашки Иванова (client_id = 1): 1+1+2 + 3+1 + 1 = 9
-- Специально 9: после создания триггера бонусов добавим 10-ю чашку
-- и увидим, как сработает начисление бонуса
SELECT c.last_name, SUM(oi.quantity) AS cups
FROM Clients c
JOIN Orders o  ON o.client_id = c.client_id
JOIN Order_Items oi ON oi.order_id = o.order_id
WHERE c.client_id = 1
GROUP BY c.last_name;  -- ожидаем 9

-- Остатки на складе ПОКА не меняются (триггеров ещё нет):
SELECT ingredient_name, stock_quantity FROM Ingredients;
-- 10000 / 20000 / 3000 / 5000