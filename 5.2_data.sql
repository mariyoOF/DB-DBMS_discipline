-- =========================================================
-- Лабораторная работа №5, часть 1
-- DML: INSERT / UPDATE / DELETE
-- =========================================================

USE coffee_shop;

INSERT INTO locations VALUES
('001', 'г. Москва, ул. Ленина, 10', 'UTC+3'),
('002', 'г. Москва, пр. Мира, 25',   'UTC+3'),
('003', 'г. Казань, ул. Баумана, 5', 'UTC+3');

INSERT INTO roles VALUES
('01', 'Бариста'),
('02', 'Управляющий'),
('03', 'Владелец');

INSERT INTO employees VALUES
('0001', 'Иванов И.И.',  '01', '001', '2024-01-15'),
('0002', 'Петрова А.С.', '02', '001', '2024-02-01'),
('0003', 'Сидоров П.П.', '01', '002', '2024-03-10');

INSERT INTO shifts VALUES
('00001', '2025-11-10', '08:00:00', '16:00:00', '0001'),
('00002', '2025-11-10', '16:00:00', '23:00:00', '0002');

INSERT INTO payment_methods VALUES
('01', 'Наличные'),
('02', 'Карта'),
('03', 'СБП');

INSERT INTO order_types VALUES
('01', 'На месте'),
('02', 'С собой');

INSERT INTO receipts VALUES
('000001', '2025-11-10 09:15:00', 570.00, '00001', '02', '01'),
('000002', '2025-11-10 10:30:00', 280.00, '00001', '01', '02');

INSERT INTO categories VALUES
('01', 'Напитки'),
('02', 'Еда'),
('03', 'Десерты');

INSERT INTO products VALUES
('0001', 'Латте',             '01', 250.00,  90.00, 'порция', 'active'),
('0002', 'Сэндвич с курицей', '02', 320.00, 140.00, 'шт.',    'active'),
('0003', 'Чизкейк',           '03', 280.00, 110.00, 'шт.',    'active');

INSERT INTO receipt_items VALUES
('000001', '0001', 1, 250.00, 250.00),
('000001', '0002', 1, 320.00, 320.00),
('000002', '0003', 1, 280.00, 280.00);

INSERT INTO suppliers VALUES
('001', 'ООО «Кофе-Опт»',    '+7 900 111-22-33'),
('002', 'ООО «Молоко-Плюс»', '+7 900 444-55-66');

INSERT INTO deliveries VALUES
('00001', '2025-11-08', '001', 'ВСД-123456'),
('00002', '2025-11-09', '002', NULL);

INSERT INTO raw_materials VALUES
('0001', 'Зерно арабика', 'кг', '001'),
('0002', 'Молоко 3,2%',   'л',  '002');

INSERT INTO delivery_items VALUES
('00001', '0001', 10.000, 1200.00),
('00002', '0002', 20.000,   80.00);

INSERT INTO writeoff_reasons VALUES
('01', 'Порча'),
('02', 'Брак'),
('03', 'Истечение срока');

INSERT INTO writeoffs VALUES
('00001', '2025-11-09', '01', '0002', '0001', 1.500, 'Просрочено');

INSERT INTO user_roles VALUES
('01', 'Владелец'),
('02', 'Управляющий'),
('03', 'Аналитик');

INSERT INTO users VALUES
('001', 'owner',     'hash_owner',   '01'),
('002', 'manager01', 'hash_manager', '02'),
('003', 'analyst',   'hash_analyst', '03');

INSERT INTO analytics VALUES
('000001', '2025-11-10', '001', 25000.00, 450.00, 12000.00, 55),
('000002', '2025-11-10', '002', 18000.00, 380.00,  8000.00, 47);

-- ---------- UPDATE ----------

UPDATE products
SET sale_price = sale_price + 10
WHERE product_code = '0001';

UPDATE products
SET status = 'archive'
WHERE product_code = '0003';

-- ---------- DELETE ----------

DELETE FROM analytics
WHERE indicator_code = '000002';

DELETE FROM writeoffs
WHERE writeoff_code = '00001';
