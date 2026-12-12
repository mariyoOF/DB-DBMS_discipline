-- =========================================================
-- Лабораторная работа №5, часть 1
-- Создание структуры БД «Сеть кофеен»
-- СУБД: MySQL 8+
-- =========================================================

DROP DATABASE IF EXISTS coffee_shop;
CREATE DATABASE coffee_shop
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE coffee_shop;

-- ---------- Справочники ----------

CREATE TABLE locations (
    location_code CHAR(3)      NOT NULL,
    location_name VARCHAR(200) NOT NULL,
    time_zone     VARCHAR(20)  NOT NULL,
    PRIMARY KEY (location_code)
) ENGINE=InnoDB;

CREATE TABLE roles (
    role_code CHAR(2)     NOT NULL,
    role_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (role_code)
) ENGINE=InnoDB;

CREATE TABLE payment_methods (
    payment_code CHAR(2)     NOT NULL,
    payment_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (payment_code)
) ENGINE=InnoDB;

CREATE TABLE order_types (
    order_type_code CHAR(2)     NOT NULL,
    order_type_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (order_type_code)
) ENGINE=InnoDB;

CREATE TABLE categories (
    category_code CHAR(2)     NOT NULL,
    category_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (category_code)
) ENGINE=InnoDB;

CREATE TABLE suppliers (
    supplier_code CHAR(3)      NOT NULL,
    supplier_name VARCHAR(150) NOT NULL,
    contacts      VARCHAR(200),
    PRIMARY KEY (supplier_code)
) ENGINE=InnoDB;

CREATE TABLE writeoff_reasons (
    reason_code CHAR(2)     NOT NULL,
    reason_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (reason_code)
) ENGINE=InnoDB;

CREATE TABLE user_roles (
    user_role_code CHAR(2)     NOT NULL,
    user_role_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (user_role_code)
) ENGINE=InnoDB;

-- ---------- Основные таблицы ----------

CREATE TABLE employees (
    employee_code CHAR(4)      NOT NULL,
    full_name     VARCHAR(150) NOT NULL,
    role_code     CHAR(2)      NOT NULL,
    location_code CHAR(3)      NOT NULL,
    hire_date     DATE         NOT NULL,
    PRIMARY KEY (employee_code),
    CONSTRAINT fk_emp_role     FOREIGN KEY (role_code)     REFERENCES roles(role_code),
    CONSTRAINT fk_emp_location FOREIGN KEY (location_code) REFERENCES locations(location_code)
) ENGINE=InnoDB;

CREATE TABLE shifts (
    shift_code    CHAR(5)  NOT NULL,
    shift_date    DATE     NOT NULL,
    start_time    TIME     NOT NULL,
    end_time      TIME     NOT NULL,
    employee_code CHAR(4)  NOT NULL,
    PRIMARY KEY (shift_code),
    CONSTRAINT fk_shift_emp FOREIGN KEY (employee_code) REFERENCES employees(employee_code),
    CONSTRAINT chk_shift_time CHECK (end_time > start_time)
) ENGINE=InnoDB;

CREATE TABLE receipts (
    receipt_code     CHAR(6)       NOT NULL,
    receipt_datetime DATETIME      NOT NULL,
    total_amount     DECIMAL(10,2) NOT NULL,
    shift_code       CHAR(5)       NOT NULL,
    payment_code     CHAR(2)       NOT NULL,
    order_type_code  CHAR(2)       NOT NULL,
    PRIMARY KEY (receipt_code),
    CONSTRAINT fk_rec_shift   FOREIGN KEY (shift_code)      REFERENCES shifts(shift_code),
    CONSTRAINT fk_rec_payment FOREIGN KEY (payment_code)    REFERENCES payment_methods(payment_code),
    CONSTRAINT fk_rec_type    FOREIGN KEY (order_type_code) REFERENCES order_types(order_type_code),
    CONSTRAINT chk_rec_total  CHECK (total_amount >= 0)
) ENGINE=InnoDB;

CREATE TABLE products (
    product_code  CHAR(4)      NOT NULL,
    product_name  VARCHAR(100) NOT NULL,
    category_code CHAR(2)      NOT NULL,
    sale_price    DECIMAL(8,2) NOT NULL,
    cost_price    DECIMAL(8,2) NOT NULL,
    unit          VARCHAR(20)  NOT NULL,
    status        VARCHAR(10)  NOT NULL DEFAULT 'active',
    PRIMARY KEY (product_code),
    CONSTRAINT fk_prod_cat     FOREIGN KEY (category_code) REFERENCES categories(category_code),
    CONSTRAINT chk_prod_price  CHECK (sale_price >= 0 AND cost_price >= 0),
    CONSTRAINT chk_prod_status CHECK (status IN ('active','archive'))
) ENGINE=InnoDB;

CREATE TABLE receipt_items (
    receipt_code CHAR(6)       NOT NULL,
    product_code CHAR(4)       NOT NULL,
    quantity     INT           NOT NULL,
    unit_price   DECIMAL(8,2)  NOT NULL,
    line_amount  DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (receipt_code, product_code),
    CONSTRAINT fk_ri_receipt FOREIGN KEY (receipt_code) REFERENCES receipts(receipt_code),
    CONSTRAINT fk_ri_product FOREIGN KEY (product_code) REFERENCES products(product_code),
    CONSTRAINT chk_ri_qty    CHECK (quantity > 0)
) ENGINE=InnoDB;

CREATE TABLE deliveries (
    delivery_code CHAR(5)  NOT NULL,
    delivery_date DATE     NOT NULL,
    supplier_code CHAR(3)  NOT NULL,
    mercury_link  VARCHAR(200),
    PRIMARY KEY (delivery_code),
    CONSTRAINT fk_del_supplier FOREIGN KEY (supplier_code) REFERENCES suppliers(supplier_code)
) ENGINE=InnoDB;

CREATE TABLE raw_materials (
    material_code CHAR(4)      NOT NULL,
    material_name VARCHAR(100) NOT NULL,
    unit          VARCHAR(20)  NOT NULL,
    supplier_code CHAR(3)      NOT NULL,
    PRIMARY KEY (material_code),
    CONSTRAINT fk_mat_supplier FOREIGN KEY (supplier_code) REFERENCES suppliers(supplier_code)
) ENGINE=InnoDB;

CREATE TABLE delivery_items (
    delivery_code  CHAR(5)       NOT NULL,
    material_code  CHAR(4)       NOT NULL,
    quantity       DECIMAL(10,3) NOT NULL,
    price_per_unit DECIMAL(8,2)  NOT NULL,
    PRIMARY KEY (delivery_code, material_code),
    CONSTRAINT fk_di_delivery FOREIGN KEY (delivery_code) REFERENCES deliveries(delivery_code),
    CONSTRAINT fk_di_material FOREIGN KEY (material_code) REFERENCES raw_materials(material_code),
    CONSTRAINT chk_di_qty     CHECK (quantity > 0),
    CONSTRAINT chk_di_price   CHECK (price_per_unit >= 0)
) ENGINE=InnoDB;

CREATE TABLE writeoffs (
    writeoff_code CHAR(5)       NOT NULL,
    writeoff_date DATE          NOT NULL,
    reason_code   CHAR(2)       NOT NULL,
    material_code CHAR(4)       NOT NULL,
    employee_code CHAR(4)       NOT NULL,
    quantity      DECIMAL(10,3) NOT NULL,
    note          VARCHAR(255),
    PRIMARY KEY (writeoff_code),
    CONSTRAINT fk_wo_reason   FOREIGN KEY (reason_code)   REFERENCES writeoff_reasons(reason_code),
    CONSTRAINT fk_wo_material FOREIGN KEY (material_code) REFERENCES raw_materials(material_code),
    CONSTRAINT fk_wo_emp      FOREIGN KEY (employee_code) REFERENCES employees(employee_code),
    CONSTRAINT chk_wo_qty     CHECK (quantity > 0)
) ENGINE=InnoDB;

CREATE TABLE users (
    user_code      CHAR(3)      NOT NULL,
    login          VARCHAR(50)  NOT NULL UNIQUE,
    password_hash  VARCHAR(255) NOT NULL,
    user_role_code CHAR(2)      NOT NULL,
    PRIMARY KEY (user_code),
    CONSTRAINT fk_user_role FOREIGN KEY (user_role_code) REFERENCES user_roles(user_role_code)
) ENGINE=InnoDB;

CREATE TABLE analytics (
    indicator_code CHAR(6)       NOT NULL,
    indicator_date DATE          NOT NULL,
    location_code  CHAR(3)       NOT NULL,
    daily_revenue  DECIMAL(12,2) NOT NULL DEFAULT 0,
    avg_check      DECIMAL(10,2) NOT NULL DEFAULT 0,
    margin         DECIMAL(12,2) NOT NULL DEFAULT 0,
    traffic        INT           NOT NULL DEFAULT 0,
    PRIMARY KEY (indicator_code),
    CONSTRAINT fk_an_location FOREIGN KEY (location_code) REFERENCES locations(location_code),
    CONSTRAINT chk_an_revenue CHECK (daily_revenue >= 0),
    CONSTRAINT chk_an_traffic CHECK (traffic >= 0)
) ENGINE=InnoDB;

-- ---------- ALTER TABLE (демонстрация изменения структуры) ----------

ALTER TABLE employees ADD COLUMN email VARCHAR(100);
ALTER TABLE writeoffs MODIFY COLUMN note TEXT;
ALTER TABLE employees DROP COLUMN email;
