-- Project: Retail Order Management Database
-- Optional extra: negative tests that PROVE the constraints work.
-- Every statement below is EXPECTED TO FAIL. Everything is rolled back at the end.
-- Run after 01_schema_and_seed.sql. In Workbench, run statement by statement
-- (Ctrl+Enter) so you can see each error message in the Output panel.

USE retail_order_management;
START TRANSACTION;

-- T1 UNIQUE: duplicate customer email
INSERT INTO customers (first_name, last_name, email) VALUES ('Test','User','ayesha.rahman@example.com');

-- T2 NOT NULL: customer without first name
INSERT INTO customers (first_name, last_name, email) VALUES (NULL,'User','null.name@example.com');

-- T3 CHECK: product with negative price
INSERT INTO products (category_id, product_name, sku, unit_price, stock_quantity) VALUES (1,'Bad Price','SKU-BAD-1',-5.00,10);

-- T4 CHECK: product with negative stock
INSERT INTO products (category_id, product_name, sku, unit_price, stock_quantity) VALUES (1,'Bad Stock','SKU-BAD-2',50.00,-1);

-- T5 UNIQUE: duplicate SKU
INSERT INTO products (category_id, product_name, sku, unit_price, stock_quantity) VALUES (1,'Dup SKU','ELEC-MOU-001',50.00,1);

-- T6 FOREIGN KEY: order for a customer that does not exist
INSERT INTO orders (customer_id, shipping_city) VALUES (999,'Dhaka');

-- T7 FOREIGN KEY: product in a category that does not exist
INSERT INTO products (category_id, product_name, sku, unit_price, stock_quantity) VALUES (99,'No Category','SKU-BAD-3',50.00,1);

-- T8 CHECK: order item with quantity 0
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES (6,1,0,850.00);

-- T9 UNIQUE (composite): same product twice in one order
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES (1,1,1,850.00);

-- T10 CHECK: payment amount of 0
INSERT INTO payments (order_id, amount, payment_method, payment_status) VALUES (1,0,'Cash','Paid');

-- T11 UNIQUE: duplicate transaction reference
INSERT INTO payments (order_id, amount, payment_method, payment_status, transaction_ref) VALUES (1,100,'Cash','Paid','TXN-2026-0001');

-- T12 ENUM: invalid order status
INSERT INTO orders (customer_id, order_status, shipping_city) VALUES (1,'Unknown','Dhaka');

-- T13 FOREIGN KEY (RESTRICT): delete a customer who already has orders
DELETE FROM customers WHERE customer_id = 1;

-- T14 ON DELETE CASCADE (this one SHOULD succeed): deleting an order removes its items
SELECT COUNT(*) AS items_before FROM order_items WHERE order_id = 6;
DELETE FROM payments WHERE order_id = 6;   -- payments has no cascade, so remove it first
DELETE FROM orders   WHERE order_id = 6;
SELECT COUNT(*) AS items_after  FROM order_items WHERE order_id = 6;

ROLLBACK;
-- Verify nothing changed after ROLLBACK (expected: 6 orders, 10 items)
SELECT (SELECT COUNT(*) FROM orders) AS orders_count, (SELECT COUNT(*) FROM order_items) AS items_count;
