SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `order_items`;
DROP TABLE IF EXISTS `orders`;
DROP TABLE IF EXISTS `menu_items`;
DROP TABLE IF EXISTS `categories`;
DROP TABLE IF EXISTS `users`;

CREATE TABLE `users` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `login` VARCHAR(50) NOT NULL,
  `first_name` VARCHAR(60) NULL,
  `last_name` VARCHAR(60) NULL,
  `phone` VARCHAR(25) NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `role` ENUM('client', 'manager') NOT NULL DEFAULT 'client',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_login` (`login`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `categories` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `sort_order` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_categories_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `menu_items` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `category_id` INT NOT NULL,
  `title` VARCHAR(150) NOT NULL,
  `description` TEXT NULL,
  `price` DECIMAL(10,2) NOT NULL,
  `portion` INT NOT NULL DEFAULT 100,
  `unit` ENUM('ml','g') NOT NULL DEFAULT 'g',
  `large_portion` INT NULL,
  `large_price` DECIMAL(10,2) NULL,
  `image` VARCHAR(255) NOT NULL DEFAULT 'default.jpg',
  `is_available` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  CONSTRAINT `chk_menu_portion` CHECK (`portion` > 0 AND `price` > 0),
  CONSTRAINT `chk_menu_large` CHECK ((`large_portion` IS NULL AND `large_price` IS NULL) OR (`unit` = 'ml' AND `large_portion` IS NOT NULL AND `large_price` IS NOT NULL AND `large_portion` > `portion` AND `large_price` > 0)),
  KEY `idx_menu_category` (`category_id`),
  CONSTRAINT `fk_menu_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_menu_price` CHECK (`price` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `orders` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `user_id` INT NOT NULL,
  `status` ENUM('new', 'cooking', 'ready', 'completed', 'cancelled') NOT NULL DEFAULT 'new',
  `total_price` DECIMAL(10,2) NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_orders_user` (`user_id`),
  CONSTRAINT `fk_orders_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `order_items` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `order_id` INT NOT NULL,
  `menu_item_id` INT NOT NULL,
  `quantity` INT NOT NULL,
  `price_per_item` DECIMAL(10,2) NOT NULL,
  `portion_label` VARCHAR(30) NOT NULL DEFAULT '',
  PRIMARY KEY (`id`),
  KEY `idx_oi_order` (`order_id`),
  KEY `idx_oi_menu_item` (`menu_item_id`),
  CONSTRAINT `fk_oi_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_oi_menu_item` FOREIGN KEY (`menu_item_id`) REFERENCES `menu_items` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_oi_quantity_positive` CHECK (`quantity` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO `categories` (`id`, `name`, `sort_order`) VALUES
(1, 'Кофе', 1),
(2, 'Напитки', 2),
(3, 'Выпечка и десерты', 3);

INSERT INTO `menu_items` (`id`, `category_id`, `title`, `description`, `price`, `image`, `is_available`) VALUES
(1, 1, 'Капучино', 'Классический итальянский кофе с плотной молочной пенкой.', 250.00, 'cappuccino.jpg', 1),
(2, 1, 'Латте', 'Нежный кофейный напиток с большим количеством взбитого молока.', 280.00, 'latte.jpg', 1),
(3, 1, 'Американо', 'Классический чёрный кофе на основе двойного эспрессо.', 180.00, 'americano.jpg', 1),
(4, 1, 'Раф Ванильный', 'Сливочный кофейный напиток с натуральным ванильным сахаром.', 290.00, 'raf.jpg', 1),
(5, 1, 'Флэт Уайт', 'Насыщенный вкус двойного ристретто с тонким слоем молочной пены.', 260.00, 'flatwhite.jpg', 1),
(6, 1, 'Эспрессо двойной', 'Плотный и бодрящий шот свежеобжаренной арабики.', 150.00, 'espresso.jpg', 1),
(7, 2, 'Матча Латте', 'Японский зелёный чай матча со взбитым молоком.', 320.00, 'matcha.jpg', 1),
(8, 2, 'Какао на молоке', 'Тёплый шоколадный напиток с лёгкой воздушной пенкой.', 220.00, 'cocoa.jpg', 1),
(9, 2, 'Чай облепиховый', 'Согревающий ягодный напиток с мёдом и апельсином.', 240.00, 'sea_buckthorn.jpg', 1),
(10, 2, 'Айс Латте Карамель', 'Охлаждённый кофейный напиток со льдом и карамельным сиропом.', 270.00, 'iced_latte.jpg', 1),
(11, 2, 'Лимонад Маракуйя', 'Освежающий напиток с пюре маракуйи и свежей мятой.', 230.00, 'lemonade.jpg', 1),
(12, 3, 'Круассан миндальный', 'Свежая слоёная выпечка с хрустящей корочкой и миндальным кремом.', 160.00, 'croissant.jpg', 1),
(13, 3, 'Сырники со сметаной', 'Домашние творожные сырники из фермерского творога (2 шт.).', 240.00, 'syrniki.jpg', 1),
(14, 3, 'Сэндвич с курицей и сыром', 'Хрустящий тост с запечённым куриным филе, сыром и соусом.', 260.00, 'sandwich.jpg', 1),
(15, 3, 'Булочка с корицей', 'Сдобная выпечка с ароматной корицей и сливочной глазурью.', 170.00, 'cinnamon.jpg', 1),
(16, 3, 'Чизкейк Нью-Йорк', 'Классический сливочный десерт на песочной основе.', 280.00, 'cheesecake.jpg', 1);

INSERT INTO `users` (`id`, `login`, `first_name`, `last_name`, `phone`, `password_hash`, `role`) VALUES
(1, 'manager_cafe', 'Елена', 'Соколова', '+7 (900) 111-22-33', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'manager'),
(2, 'student_ivanov', 'Алексей', 'Иванов', '+7 (900) 222-33-44', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'client'),
(3, 'student_petrova', 'Мария', 'Петрова', '+7 (900) 333-44-55', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'client');

INSERT INTO `orders` (`id`, `user_id`, `status`, `total_price`) VALUES
(1, 2, 'completed', 500.00),
(2, 3, 'ready', 320.00),
(3, 2, 'new', 280.00);

INSERT INTO `order_items` (`id`, `order_id`, `menu_item_id`, `quantity`, `price_per_item`) VALUES
(1, 1, 1, 2, 250.00),
(2, 2, 7, 1, 320.00),
(3, 3, 2, 1, 280.00);

UPDATE menu_items SET portion=300, unit='ml', large_portion=400, large_price=300 WHERE id=1;
UPDATE menu_items SET portion=300, unit='ml', large_portion=400, large_price=330 WHERE id=2;
UPDATE menu_items SET portion=300, unit='ml', large_portion=400, large_price=220 WHERE id=3;
UPDATE menu_items SET portion=300, unit='ml', large_portion=400, large_price=340 WHERE id=4;
UPDATE menu_items SET portion=250, unit='ml', large_portion=350, large_price=310 WHERE id=5;
UPDATE menu_items SET portion=60, unit='ml', large_portion=90, large_price=200 WHERE id=6;
UPDATE menu_items SET portion=300, unit='ml', large_portion=400, large_price=370 WHERE id=7;
UPDATE menu_items SET portion=300, unit='ml', large_portion=400, large_price=270 WHERE id=8;
UPDATE menu_items SET portion=400, unit='ml', large_portion=500, large_price=290 WHERE id=9;
UPDATE menu_items SET portion=300, unit='ml', large_portion=400, large_price=320 WHERE id=10;
UPDATE menu_items SET portion=400, unit='ml', large_portion=500, large_price=280 WHERE id=11;
UPDATE menu_items SET portion=95, unit='g', large_portion=NULL, large_price=NULL WHERE id=12;
UPDATE menu_items SET portion=180, unit='g', large_portion=NULL, large_price=NULL WHERE id=13;
UPDATE menu_items SET portion=220, unit='g', large_portion=NULL, large_price=NULL WHERE id=14;
UPDATE menu_items SET portion=110, unit='g', large_portion=NULL, large_price=NULL WHERE id=15;
UPDATE menu_items SET portion=130, unit='g', large_portion=NULL, large_price=NULL WHERE id=16;
UPDATE order_items oi JOIN menu_items m ON m.id=oi.menu_item_id SET oi.portion_label=CONCAT(m.portion, IF(m.unit='ml',' мл',' г'));

INSERT INTO menu_items (category_id,title,description,price,image,portion,unit,large_portion,large_price) VALUES
(1,'Латте ванильный','Кофе с молоком и ванильным сиропом.',290,'latte.jpg',300,'ml',400,340),
(1,'Капучино карамельный','Капучино с карамельным сиропом.',280,'cappuccino.jpg',300,'ml',400,330),
(2,'Какао ванильное','Какао с молоком и ванилью.',240,'cocoa.jpg',300,'ml',400,290),
(3,'Круассан классический','Слоёная выпечка без начинки.',130,'croissant.jpg',75,'g',NULL,NULL),
(3,'Сэндвич с сыром','Тост с сыром.',210,'sandwich.jpg',180,'g',NULL,NULL);
