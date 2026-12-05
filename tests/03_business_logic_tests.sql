-- =====================================================================
-- 03_business_logic_tests.sql | Trigger, procedure & view tests (TC-B01..B13)
-- Builds a new order inside a transaction, verifies side-effects, rolls back.
-- Baseline stock: product 1 = 50, product 4 = 100, product 11 = 5
-- =====================================================================
USE ecommerce_db;
START TRANSACTION;

INSERT INTO orders (customer_id, status) VALUES (1, 'pending');
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (@oid, 1, 2, 1200.00), (@oid, 4, 1, 650.00);

-- ---- Trigger: stock deduction, total calculation, audit log ----
CALL sp_assert_equals('TC-B01','Business Logic','Stock of product 1 reduced by ordered qty (50 -> 48)','48',
  "SELECT stock_qty FROM products WHERE product_id=1");
CALL sp_assert_equals('TC-B02','Business Logic','Stock of product 4 reduced by ordered qty (100 -> 99)','99',
  "SELECT stock_qty FROM products WHERE product_id=4");
CALL sp_assert_equals('TC-B03','Business Logic','Order total auto-calculated (2x1200 + 1x650)','3050.00',
  CONCAT("SELECT total_amount FROM orders WHERE order_id=", @oid));
CALL sp_assert_equals('TC-B04','Business Logic','Two stock_log ORDER rows written for the order','2',
  CONCAT("SELECT COUNT(*) FROM stock_log WHERE reason='ORDER' AND ref_order_id=", @oid));

-- ---- Trigger: business rules that must block ----
CALL sp_assert_error('TC-B05','Business Logic','Ordering more than available stock is blocked',
  CONCAT("INSERT INTO order_items(order_id,product_id,quantity,unit_price) VALUES (", @oid, ",11,6,800)"));
CALL sp_assert_error('TC-B06','Business Logic','Ordering an inactive product is blocked',
  CONCAT("INSERT INTO order_items(order_id,product_id,quantity,unit_price) VALUES (", @oid, ",12,1,500)"));

-- ---- Stored procedure: sp_cancel_order ----
CALL sp_cancel_order(@oid);
CALL sp_assert_equals('TC-B07','Business Logic','Cancel order restores stock of product 1 (48 -> 50)','50',
  "SELECT stock_qty FROM products WHERE product_id=1");
CALL sp_assert_equals('TC-B08','Business Logic','Cancel order sets status to cancelled','cancelled',
  CONCAT("SELECT status FROM orders WHERE order_id=", @oid));
CALL sp_assert_error('TC-B09','Business Logic','Cancelling an already cancelled order is blocked',
  CONCAT("CALL sp_cancel_order(", @oid, ")"));
CALL sp_assert_error('TC-B10','Business Logic','Cancelling a delivered order is blocked',
  "CALL sp_cancel_order(1)");
CALL sp_assert_error('TC-B11','Business Logic','Cancelling a non-existent order is blocked',
  "CALL sp_cancel_order(9999)");

-- ---- Views ----
CALL sp_assert_equals('TC-B12','Business Logic','vw_order_summary shows correct customer name for order 2','Karima Begum',
  "SELECT customer_name FROM vw_order_summary WHERE order_id=2");
CALL sp_assert_equals('TC-B13','Business Logic','vw_low_stock lists only active products with stock <= 10','2',
  "SELECT COUNT(*) FROM vw_low_stock");

ROLLBACK;
