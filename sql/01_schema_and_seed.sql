-- Project: Retail Order Management Database
-- DBMS: MySQL 8.0+
-- Run this file first in MySQL Workbench.

CREATE DATABASE IF NOT EXISTS retail_order_management;
USE retail_order_management;

-- Re-runnable setup: remove dependent tables first.
DROP VIEW IF EXISTS vw_order_summary;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(20),
    city VARCHAR(60),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(80) NOT NULL UNIQUE,
    description VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    product_name VARCHAR(120) NOT NULL,
    sku VARCHAR(40) NOT NULL UNIQUE,
    unit_price DECIMAL(10,2) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_products_category
        FOREIGN KEY (category_id) REFERENCES categories(category_id),
    CONSTRAINT chk_product_price CHECK (unit_price > 0),
    CONSTRAINT chk_product_stock CHECK (stock_quantity >= 0)
) ENGINE=InnoDB;

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    order_status ENUM('Pending','Processing','Shipped','Delivered','Cancelled')
        NOT NULL DEFAULT 'Pending',
    shipping_city VARCHAR(60) NOT NULL,
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
) ENGINE=InnoDB;

CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_order_items_product
        FOREIGN KEY (product_id) REFERENCES products(product_id),
    CONSTRAINT uq_order_product UNIQUE (order_id, product_id),
    CONSTRAINT chk_item_quantity CHECK (quantity > 0),
    CONSTRAINT chk_item_price CHECK (unit_price > 0)
) ENGINE=InnoDB;

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    amount DECIMAL(10,2) NOT NULL,
    payment_method ENUM('Cash','Card','Mobile Banking','Bank Transfer') NOT NULL,
    payment_status ENUM('Pending','Paid','Failed','Refunded') NOT NULL DEFAULT 'Pending',
    transaction_ref VARCHAR(80) UNIQUE,
    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id) REFERENCES orders(order_id),
    CONSTRAINT chk_payment_amount CHECK (amount > 0)
) ENGINE=InnoDB;

-- Helpful indexes for common filtering and joining.
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);
CREATE INDEX idx_orders_status ON orders(order_status);
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_order_items_product ON order_items(product_id);
CREATE INDEX idx_payments_status ON payments(payment_status);

-- Sample master data.
INSERT INTO customers (first_name, last_name, email, phone, city) VALUES
('Ayesha','Rahman','ayesha.rahman@example.com','01710000001','Dhaka'),
('Tanvir','Hasan','tanvir.hasan@example.com','01810000002','Chattogram'),
('Nusrat','Jahan','nusrat.jahan@example.com','01910000003','Dhaka'),
('Sakib','Ahmed','sakib.ahmed@example.com','01610000004','Sylhet'),
('Farzana','Akter','farzana.akter@example.com','01510000005','Rajshahi');

INSERT INTO categories (category_name, description) VALUES
('Electronics','Electronic devices and accessories'),
('Home & Kitchen','Products for home and kitchen'),
('Books','Printed books and learning materials');

INSERT INTO products (category_id, product_name, sku, unit_price, stock_quantity) VALUES
(1,'Wireless Mouse','ELEC-MOU-001',850.00,45),
(1,'Mechanical Keyboard','ELEC-KEY-002',3200.00,20),
(1,'USB-C Charger','ELEC-CHG-003',1250.00,35),
(2,'Electric Kettle','HOME-KET-001',1850.00,18),
(2,'Water Bottle','HOME-BOT-002',450.00,60),
(3,'SQL for Beginners','BOOK-SQL-001',650.00,30),
(3,'Software Testing Fundamentals','BOOK-QA-002',780.00,25);

-- Orders use explicit dates to make reporting results predictable.
INSERT INTO orders (customer_id, order_date, order_status, shipping_city) VALUES
(1,'2026-01-05 10:15:00','Delivered','Dhaka'),
(2,'2026-01-08 12:30:00','Shipped','Chattogram'),
(1,'2026-02-02 09:20:00','Processing','Dhaka'),
(3,'2026-02-10 16:45:00','Delivered','Dhaka'),
(4,'2026-02-15 11:00:00','Cancelled','Sylhet'),
(5,'2026-03-01 14:10:00','Pending','Rajshahi');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1,1,2,850.00),
(1,6,1,650.00),
(2,2,1,3200.00),
(2,3,1,1250.00),
(3,4,1,1850.00),
(3,5,2,450.00),
(4,7,2,780.00),
(4,6,1,650.00),
(5,1,1,850.00),
(6,3,2,1250.00);

INSERT INTO payments (order_id, amount, payment_method, payment_status, transaction_ref) VALUES
(1,2350.00,'Card','Paid','TXN-2026-0001'),
(2,4450.00,'Mobile Banking','Paid','TXN-2026-0002'),
(3,2750.00,'Cash','Pending','TXN-2026-0003'),
(4,2210.00,'Bank Transfer','Paid','TXN-2026-0004'),
(5,850.00,'Card','Refunded','TXN-2026-0005'),
(6,2500.00,'Mobile Banking','Pending','TXN-2026-0006');

-- View: one row per order with customer and calculated order value.
CREATE VIEW vw_order_summary AS
SELECT
    o.order_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    o.order_date,
    o.order_status,
    o.shipping_city,
    SUM(oi.quantity * oi.unit_price) AS order_total
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id, c.first_name, c.last_name, c.email,
         o.order_date, o.order_status, o.shipping_city;
