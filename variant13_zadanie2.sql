CREATE DATABASE IF NOT EXISTS Kofeynya13_ShubinaDasha
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;

USE Kofeynya13_ShubinaDasha;


-- УДАЛЕНИЕ ТАБЛИЦ (в обратном порядке связей, для повторного запуска)
DROP TABLE IF EXISTS Order_Items;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Shifts;
DROP TABLE IF EXISTS Recipe_Ingredients;
DROP TABLE IF EXISTS Drink_Prices;
DROP TABLE IF EXISTS Modifiers;
DROP TABLE IF EXISTS Ingredients;
DROP TABLE IF EXISTS Suppliers;
DROP TABLE IF EXISTS Drinks;
DROP TABLE IF EXISTS Sizes;
DROP TABLE IF EXISTS Baristas;
DROP TABLE IF EXISTS Clients;


-- СПРАВОЧНИКИ (без внешних ключей)

-- 1. Клиенты (карта лояльности)
CREATE TABLE Clients (
    client_id      INT AUTO_INCREMENT PRIMARY KEY,
    last_name      VARCHAR(50)  NOT NULL,
    first_name     VARCHAR(50)  NOT NULL,
    middle_name    VARCHAR(50)  NULL,
    phone          VARCHAR(20)  NOT NULL,
    email          VARCHAR(100) NULL,
    loyalty_points INT          NOT NULL DEFAULT 0,
    created_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. Бариста
CREATE TABLE Baristas (
    barista_id  INT AUTO_INCREMENT PRIMARY KEY,
    last_name   VARCHAR(50) NOT NULL,
    first_name  VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50) NULL,
    phone       VARCHAR(20) NOT NULL,
    hire_date   DATE        NOT NULL
);

-- 3. Напитки (меню)
CREATE TABLE Drinks (
    drink_id   INT AUTO_INCREMENT PRIMARY KEY,
    drink_name VARCHAR(100) NOT NULL,
    description TEXT        NULL,
    is_active   BOOLEAN     NOT NULL DEFAULT TRUE
);

-- 4. Размеры напитков
CREATE TABLE Sizes (
    size_id   INT AUTO_INCREMENT PRIMARY KEY,
    size_name VARCHAR(10) NOT NULL,
    volume_ml INT         NOT NULL
);

-- 5. Поставщики
CREATE TABLE Suppliers (
    supplier_id   INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    contact_phone VARCHAR(20)  NOT NULL,
    contact_email VARCHAR(100) NULL
);

-- СПРАВОЧНИКИ С ВНЕШНИМИ КЛЮЧАМИ

-- 6. Ингредиенты (склад)
CREATE TABLE Ingredients (
    ingredient_id   INT AUTO_INCREMENT PRIMARY KEY,
    ingredient_name VARCHAR(100)  NOT NULL,
    unit_type       VARCHAR(20)   NOT NULL,
    stock_quantity  DECIMAL(10,2) NOT NULL DEFAULT 0,
    purchase_price  DECIMAL(10,2) NOT NULL,   -- закупочная цена (скрыта от бариста, п.3)
    supplier_id     INT           NOT NULL
);

-- 7. Модификаторы (сиропы, доп. молоко)
CREATE TABLE Modifiers (
    modifier_id   INT AUTO_INCREMENT PRIMARY KEY,
    modifier_name VARCHAR(50)   NOT NULL,
    price_add     DECIMAL(10,2) NOT NULL,
    is_active     BOOLEAN       NOT NULL DEFAULT TRUE
);

-- СВЯЗУЮЩИЕ ТАБЛИЦЫ

-- 8. Цены напитков по размерам
CREATE TABLE Drink_Prices (
    price_id   INT AUTO_INCREMENT PRIMARY KEY,
    drink_id   INT           NOT NULL,
    size_id    INT           NOT NULL,
    price      DECIMAL(10,2) NOT NULL,
    valid_from DATE          NOT NULL,
    CONSTRAINT uq_drink_size UNIQUE (drink_id, size_id)
);

-- 9. Рецепт напитка (состав)
CREATE TABLE Recipe_Ingredients (
    recipe_id         INT AUTO_INCREMENT PRIMARY KEY,
    drink_id          INT           NOT NULL,
    ingredient_id     INT           NOT NULL,
    quantity_required DECIMAL(10,2) NOT NULL,   -- расход на базовый размер
    CONSTRAINT uq_recipe UNIQUE (drink_id, ingredient_id)
);

-- ТРАНЗАКЦИОННЫЕ ТАБЛИЦЫ

-- 10. Смены бариста (касса смены)
CREATE TABLE Shifts (
    shift_id   INT AUTO_INCREMENT PRIMARY KEY,
    barista_id INT           NOT NULL,
    shift_date DATE          NOT NULL,
    start_time TIME          NOT NULL,
    end_time   TIME          NOT NULL,
    cash_open  DECIMAL(10,2) NOT NULL DEFAULT 0,
    cash_close DECIMAL(10,2) NULL
);

-- 11. Заказы (шапка)
CREATE TABLE Orders (
    order_id     INT AUTO_INCREMENT PRIMARY KEY,
    client_id    INT          NOT NULL,
    barista_id   INT          NOT NULL,
    shift_id     INT          NOT NULL,
    order_date   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) NOT NULL,
    payment_type VARCHAR(10)  NOT NULL DEFAULT 'cash',
    bonus_used   INT          NOT NULL DEFAULT 0
);

-- 12. Позиции заказа
CREATE TABLE Order_Items (
    item_id         INT AUTO_INCREMENT PRIMARY KEY,
    order_id        INT           NOT NULL,
    drink_id        INT           NOT NULL,
    size_id         INT           NOT NULL,
    modifier_id     INT           NULL,
    quantity        INT           NOT NULL DEFAULT 1,
    price_at_moment DECIMAL(10,2) NOT NULL   -- цена на момент покупки
);

-- ВНЕШНИЕ КЛЮЧИ

ALTER TABLE Ingredients
    ADD CONSTRAINT fk_ingredients_supplier
    FOREIGN KEY (supplier_id) REFERENCES Suppliers(supplier_id);

ALTER TABLE Drink_Prices
    ADD CONSTRAINT fk_prices_drink
    FOREIGN KEY (drink_id) REFERENCES Drinks(drink_id);

ALTER TABLE Drink_Prices
    ADD CONSTRAINT fk_prices_size
    FOREIGN KEY (size_id) REFERENCES Sizes(size_id);

ALTER TABLE Recipe_Ingredients
    ADD CONSTRAINT fk_recipe_drink
    FOREIGN KEY (drink_id) REFERENCES Drinks(drink_id);

ALTER TABLE Recipe_Ingredients
    ADD CONSTRAINT fk_recipe_ingredient
    FOREIGN KEY (ingredient_id) REFERENCES Ingredients(ingredient_id);

ALTER TABLE Shifts
    ADD CONSTRAINT fk_shifts_barista
    FOREIGN KEY (barista_id) REFERENCES Baristas(barista_id);

ALTER TABLE Orders
    ADD CONSTRAINT fk_orders_client
    FOREIGN KEY (client_id) REFERENCES Clients(client_id);

ALTER TABLE Orders
    ADD CONSTRAINT fk_orders_barista
    FOREIGN KEY (barista_id) REFERENCES Baristas(barista_id);

ALTER TABLE Orders
    ADD CONSTRAINT fk_orders_shift
    FOREIGN KEY (shift_id) REFERENCES Shifts(shift_id);

ALTER TABLE Order_Items
    ADD CONSTRAINT fk_items_order
    FOREIGN KEY (order_id) REFERENCES Orders(order_id);

ALTER TABLE Order_Items
    ADD CONSTRAINT fk_items_drink
    FOREIGN KEY (drink_id) REFERENCES Drinks(drink_id);

ALTER TABLE Order_Items
    ADD CONSTRAINT fk_items_size
    FOREIGN KEY (size_id) REFERENCES Sizes(size_id);

ALTER TABLE Order_Items
    ADD CONSTRAINT fk_items_modifier
    FOREIGN KEY (modifier_id) REFERENCES Modifiers(modifier_id);

-- ИНДЕКСЫ
CREATE INDEX idx_orders_date    ON Orders(order_date);
CREATE INDEX idx_orders_client  ON Orders(client_id);
CREATE INDEX idx_orders_barista ON Orders(barista_id);
CREATE INDEX idx_items_order    ON Order_Items(order_id);
CREATE INDEX idx_items_drink    ON Order_Items(drink_id);
CREATE INDEX idx_shifts_barista ON Shifts(barista_id, shift_date);
CREATE INDEX idx_ingr_supplier  ON Ingredients(supplier_id);