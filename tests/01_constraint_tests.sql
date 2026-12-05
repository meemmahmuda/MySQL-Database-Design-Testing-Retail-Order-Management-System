-- =====================================================================
-- 01_constraint_tests.sql | Constraint & validation tests (TC-C01..C14)
-- Negative tests: the statement MUST fail. All changes are rolled back.
-- =====================================================================
USE ecommerce_db;
START TRANSACTION;

-- Unique / Not Null / Check on customers
CALL sp_assert_error('TC-C01','Constraint','Duplicate customer email is rejected (UNIQUE)',
  "INSERT INTO customers(first_name,last_name,email) VALUES ('Test','User','rahim.uddin@example.com')");
CALL sp_assert_error('TC-C02','Constraint','NULL first_name is rejected (NOT NULL)',
  "INSERT INTO customers(first_name,last_name,email) VALUES (NULL,'User','null.name@example.com')");
CALL sp_assert_error('TC-C03','Constraint','Invalid email format is rejected (CHECK)',
  "INSERT INTO customers(first_name,last_name,email) VALUES ('Bad','Email','not-an-email')");

-- Check constraints on products
CALL sp_assert_error('TC-C04','Constraint','Negative product price is rejected (CHECK)',
  "INSERT INTO products(category_id,sku,name,price,stock_qty) VALUES (1,'SKU-T-001','Test',-10,5)");
CALL sp_assert_error('TC-C05','Constraint','Negative stock quantity is rejected (CHECK)',
  "INSERT INTO products(category_id,sku,name,price,stock_qty) VALUES (1,'SKU-T-002','Test',10,-1)");
CALL sp_assert_error('TC-C06','Constraint','Duplicate product SKU is rejected (UNIQUE)',
  "INSERT INTO products(category_id,sku,name,price,stock_qty) VALUES (1,'SKU-EL-001','Dup',10,1)");

-- Foreign keys
CALL sp_assert_error('TC-C07','Constraint','Order for non-existent customer is rejected (FK)',
  "INSERT INTO orders(customer_id) VALUES (9999)");
CALL sp_assert_error('TC-C08','Constraint','Product in non-existent category is rejected (FK)',
  "INSERT INTO products(category_id,sku,name,price,stock_qty) VALUES (999,'SKU-T-003','Test',10,1)");
CALL sp_assert_error('TC-C09','Constraint','Deleting a customer who has orders is blocked (FK RESTRICT)',
  "DELETE FROM customers WHERE customer_id = 1");

-- Order items / payments / enum
CALL sp_assert_error('TC-C10','Constraint','Order item with quantity 0 is rejected (CHECK)',
  "INSERT INTO order_items(order_id,product_id,quantity,unit_price) VALUES (5,6,0,450)");
CALL sp_assert_error('TC-C11','Constraint','Same product twice in one order is rejected (UNIQUE)',
  "INSERT INTO order_items(order_id,product_id,quantity,unit_price) VALUES (1,1,1,1200)");
CALL sp_assert_error('TC-C12','Constraint','Payment amount 0 is rejected (CHECK)',
  "INSERT INTO payments(order_id,amount,method,status) VALUES (1,0,'card','success')");
CALL sp_assert_error('TC-C13','Constraint','Invalid order status value is rejected (ENUM, strict mode)',
  "INSERT INTO orders(customer_id,status) VALUES (1,'unknown')");

-- Positive test
CALL sp_assert_success('TC-C14','Constraint','Valid customer insert succeeds',
  "INSERT INTO customers(first_name,last_name,email,city) VALUES ('Valid','User','valid.user@example.com','Dhaka')");

ROLLBACK;
