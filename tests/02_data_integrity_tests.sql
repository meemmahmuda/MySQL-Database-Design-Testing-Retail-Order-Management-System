-- =====================================================================
-- 02_data_integrity_tests.sql | Data integrity & data-load checks (TC-I01..I10)
-- Each check counts "bad rows"; expected result is 0 (or the known row count).
-- =====================================================================
USE ecommerce_db;

CALL sp_assert_equals('TC-I01','Integrity','No orphan order_items (missing parent order)','0',
  "SELECT COUNT(*) FROM order_items oi LEFT JOIN orders o ON o.order_id=oi.order_id WHERE o.order_id IS NULL");
CALL sp_assert_equals('TC-I02','Integrity','No orphan orders (missing customer)','0',
  "SELECT COUNT(*) FROM orders o LEFT JOIN customers c ON c.customer_id=o.customer_id WHERE c.customer_id IS NULL");
CALL sp_assert_equals('TC-I03','Integrity','order.total_amount equals sum of its line items','0',
  "SELECT COUNT(*) FROM orders o WHERE o.total_amount <> (SELECT COALESCE(SUM(quantity*unit_price),0) FROM order_items WHERE order_id=o.order_id)");
CALL sp_assert_equals('TC-I04','Integrity','No product has negative stock','0',
  "SELECT COUNT(*) FROM products WHERE stock_qty < 0");
CALL sp_assert_equals('TC-I05','Integrity','No duplicate customer emails','0',
  "SELECT COUNT(*) FROM (SELECT email FROM customers GROUP BY email HAVING COUNT(*)>1) d");
CALL sp_assert_equals('TC-I06','Integrity','Successful payment amount matches order total','0',
  "SELECT COUNT(*) FROM payments p JOIN orders o ON o.order_id=p.order_id WHERE p.status='success' AND p.amount<>o.total_amount");
CALL sp_assert_equals('TC-I07','Integrity','Cancelled orders have no successful payment','0',
  "SELECT COUNT(*) FROM orders o JOIN payments p ON p.order_id=o.order_id WHERE o.status='cancelled' AND p.status='success'");
CALL sp_assert_equals('TC-I08','Integrity','Paid/shipped/delivered orders all have a payment','0',
  "SELECT COUNT(*) FROM orders o LEFT JOIN payments p ON p.order_id=o.order_id WHERE o.status IN ('paid','shipped','delivered') AND p.payment_id IS NULL");
CALL sp_assert_equals('TC-I09','Integrity','No order line is priced differently from product price (seed data)','0',
  "SELECT COUNT(*) FROM order_items oi JOIN products p ON p.product_id=oi.product_id WHERE oi.unit_price<>p.price");
CALL sp_assert_equals('TC-I10','Data Load','Row counts loaded correctly (customers/products/orders/items/payments)','10/12/10/16/7',
  "SELECT CONCAT((SELECT COUNT(*) FROM customers),'/',(SELECT COUNT(*) FROM products),'/',(SELECT COUNT(*) FROM orders),'/',(SELECT COUNT(*) FROM order_items),'/',(SELECT COUNT(*) FROM payments))");
