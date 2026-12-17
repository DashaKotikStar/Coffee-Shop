CREATE TABLE IF NOT EXISTS `Clients - Клиенты` (
	`client_id` INTEGER NOT NULL AUTO_INCREMENT,
	`last_name` VARCHAR(50) NOT NULL,
	`first_name` VARCHAR(50) NOT NULL,
	`middle_name` VARCHAR(50),
	`phone` VARCHAR(20) NOT NULL,
	`email` VARCHAR(100),
	`loyalty_points` INTEGER NOT NULL DEFAULT 0,
	`created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
	PRIMARY KEY(`client_id`)
);


CREATE TABLE IF NOT EXISTS `Baristas - Бариста` (
	`barista_id` INTEGER NOT NULL AUTO_INCREMENT,
	`last_name` VARCHAR(50) NOT NULL,
	`first_name` VARCHAR(50) NOT NULL,
	`middle_name` VARCHAR(50),
	`phone` VARCHAR(20) NOT NULL,
	`hire_date` DATE NOT NULL,
	PRIMARY KEY(`barista_id`)
);


CREATE TABLE IF NOT EXISTS `Drinks -  Напитки (меню)` (
	`drink_id` INTEGER NOT NULL AUTO_INCREMENT,
	`drink_name` VARCHAR(100) NOT NULL,
	`description` TEXT,
	`is_active` BOOLEAN NOT NULL DEFAULT true,
	PRIMARY KEY(`drink_id`)
);


CREATE TABLE IF NOT EXISTS `Sizes - Размеры напитков` (
	`size_id` INTEGER NOT NULL AUTO_INCREMENT,
	`size_name` VARCHAR(10) NOT NULL,
	`volume_ml` INTEGER NOT NULL,
	PRIMARY KEY(`size_id`)
);


CREATE TABLE IF NOT EXISTS `Suppliers - Поставщики` (
	`supplier_id` INTEGER NOT NULL AUTO_INCREMENT,
	`supplier_name` VARCHAR(100) NOT NULL,
	`contact_phone` VARCHAR(20) NOT NULL,
	`contact_email` VARCHAR(100),
	PRIMARY KEY(`supplier_id`)
);


CREATE TABLE IF NOT EXISTS `Ingredients -  Ингредиенты (склад)` (
	`ingredient_id` INTEGER NOT NULL AUTO_INCREMENT,
	`ingredient_name` VARCHAR(100) NOT NULL,
	`unit_type` VARCHAR(20) NOT NULL,
	`stock_quantity` DECIMAL(10,2) NOT NULL DEFAULT 0,
	`purchase_price` DECIMAL(10,2) NOT NULL,
	`supplier_id` INTEGER NOT NULL,
	PRIMARY KEY(`ingredient_id`)
);


CREATE TABLE IF NOT EXISTS `Modifiers - Модификаторы (сиропы, доп. молоко)` (
	`modifier_id` INTEGER NOT NULL AUTO_INCREMENT,
	`modifier_name` VARCHAR(50) NOT NULL,
	`price_add` DECIMAL(10,2) NOT NULL,
	`is_active` BOOLEAN NOT NULL DEFAULT true,
	PRIMARY KEY(`modifier_id`)
);


CREATE TABLE IF NOT EXISTS `Drink_Prices -  Цены нaпиткοв пo paзмерам` (
	`price_id` INTEGER NOT NULL AUTO_INCREMENT,
	`drink_id` INTEGER NOT NULL,
	`size_id` INTEGER NOT NULL,
	`price` DECIMAL(10,2) NOT NULL,
	`valid_from` DATE NOT NULL,
	PRIMARY KEY(`price_id`)
);


CREATE TABLE IF NOT EXISTS `Recipe_Ingredients - Рецепт напитка` (
	`recipe_id` INTEGER NOT NULL AUTO_INCREMENT,
	`drink_id` INTEGER NOT NULL,
	`ingredient_id` INTEGER NOT NULL,
	`quantity_required` DECIMAL(10,2) NOT NULL,
	PRIMARY KEY(`recipe_id`)
);


CREATE TABLE IF NOT EXISTS `Shifts - Смены бариста` (
	`shift_id` INTEGER NOT NULL AUTO_INCREMENT,
	`barista_id` INTEGER NOT NULL,
	`shift_date` DATE NOT NULL,
	`start_time` TIME NOT NULL,
	`end_time` TIME NOT NULL,
	`cash_open` DECIMAL(10,2) NOT NULL DEFAULT 0,
	`cash_close` DECIMAL(10,2),
	PRIMARY KEY(`shift_id`)
);


CREATE TABLE IF NOT EXISTS `Orders - Заказы (шапка)` (
	`order_id` INTEGER NOT NULL AUTO_INCREMENT,
	`client_id` INTEGER NOT NULL,
	`barista_id` INTEGER NOT NULL,
	`shift_id` INTEGER NOT NULL,
	`order_date` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
	`total_amount` DECIMAL(10,2) NOT NULL,
	`payment_type` VARCHAR(10) NOT NULL DEFAULT 'cash',
	`bonus_used` INTEGER NOT NULL DEFAULT 0,
	PRIMARY KEY(`order_id`)
);


CREATE TABLE IF NOT EXISTS `Order_Items - Позиции заказа` (
	`item_id` INTEGER NOT NULL AUTO_INCREMENT,
	`order_id` INTEGER NOT NULL,
	`drink_id` INTEGER NOT NULL,
	`size_id` INTEGER NOT NULL,
	`modifier_id` INTEGER,
	`quantity` INTEGER NOT NULL DEFAULT 1,
	`price_at_moment` DECIMAL(10,2) NOT NULL,
	PRIMARY KEY(`item_id`)
);


ALTER TABLE `Ingredients -  Ингредиенты (склад)`
ADD FOREIGN KEY(`supplier_id`) REFERENCES `Suppliers - Поставщики`(`supplier_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Drink_Prices -  Цены нaпиткοв пo paзмерам`
ADD FOREIGN KEY(`drink_id`) REFERENCES `Drinks -  Напитки (меню)`(`drink_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Drink_Prices -  Цены нaпиткοв пo paзмерам`
ADD FOREIGN KEY(`size_id`) REFERENCES `Sizes - Размеры напитков`(`size_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Recipe_Ingredients - Рецепт напитка`
ADD FOREIGN KEY(`drink_id`) REFERENCES `Drinks -  Напитки (меню)`(`drink_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Recipe_Ingredients - Рецепт напитка`
ADD FOREIGN KEY(`ingredient_id`) REFERENCES `Ingredients -  Ингредиенты (склад)`(`ingredient_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Shifts - Смены бариста`
ADD FOREIGN KEY(`barista_id`) REFERENCES `Baristas - Бариста`(`barista_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Orders - Заказы (шапка)`
ADD FOREIGN KEY(`client_id`) REFERENCES `Clients - Клиенты`(`client_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Orders - Заказы (шапка)`
ADD FOREIGN KEY(`barista_id`) REFERENCES `Baristas - Бариста`(`barista_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Orders - Заказы (шапка)`
ADD FOREIGN KEY(`shift_id`) REFERENCES `Shifts - Смены бариста`(`shift_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Order_Items - Позиции заказа`
ADD FOREIGN KEY(`order_id`) REFERENCES `Orders - Заказы (шапка)`(`order_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Order_Items - Позиции заказа`
ADD FOREIGN KEY(`drink_id`) REFERENCES `Drinks -  Напитки (меню)`(`drink_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Order_Items - Позиции заказа`
ADD FOREIGN KEY(`size_id`) REFERENCES `Sizes - Размеры напитков`(`size_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Order_Items - Позиции заказа`
ADD FOREIGN KEY(`modifier_id`) REFERENCES `Modifiers - Модификаторы (сиропы, доп. молоко)`(`modifier_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;