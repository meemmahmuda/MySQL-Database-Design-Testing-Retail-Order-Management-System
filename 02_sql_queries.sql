-- Project: Retail Order Management Database
-- Run after 01_schema_and_seed.sql.

USE retail_order_management;

-- 1. View all customers.
SELECT * FROM customers ORDER BY customer_id;

-- 2. INNER JOIN: orders with customer details.
SELECT o.order_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       o.order_date, o.order_status
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id
ORDER BY o.order_id;

-- 3. LEFT JOIN: include customers who have not placed an order.
SELECT c.customer_id, c.first_name, c.last_name, o.order_id
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
ORDER BY c.customer_id;

-- 4. Multi-table JOIN: order line details.
SELECT o.order_id, p.product_name, oi.quantity, oi.unit_price,
       (oi.quantity * oi.unit_price) AS line_total
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
ORDER BY o.order_id, p.product_name;

-- 5. GROUP BY: total sales value by order status.
SELECT o.order_status,
       SUM(oi.quantity * oi.unit_price) AS total_order_value
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_status
ORDER BY total_order_value DESC;

-- 6. HAVING: customers whose total order value is above 3000.
SELECT c.customer_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       SUM(oi.quantity * oi.unit_price) AS lifetime_order_value
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING SUM(oi.quantity * oi.unit_price) > 3000;

-- 7. Subquery: products priced above the average product price.
SELECT product_name, unit_price
FROM products
WHERE unit_price > (SELECT AVG(unit_price) FROM products)
ORDER BY unit_price DESC;

-- 8. IN operator: orders in selected statuses.
SELECT order_id, customer_id, order_status
FROM orders
WHERE order_status IN ('Shipped', 'Delivered');

-- 9. BETWEEN operator: products within a price range.
SELECT product_name, unit_price
FROM products
WHERE unit_price BETWEEN 500 AND 2000
ORDER BY unit_price;

-- 10. CASE: readable payment status.
SELECT payment_id, order_id, amount,
       CASE
           WHEN payment_status = 'Paid' THEN 'Successful'
           WHEN payment_status = 'Refunded' THEN 'Refund completed'
           WHEN payment_status = 'Failed' THEN 'Unsuccessful'
           ELSE 'Action required'
       END AS payment_result
FROM payments;

-- 11. Aggregate: product quantity sold.
SELECT p.product_name, SUM(oi.quantity) AS total_quantity_sold
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_quantity_sold DESC;

-- 12. View usage.
SELECT * FROM vw_order_summary ORDER BY order_date DESC;

-- 13. Find orders that have no payment record (expected: no rows in sample data).
SELECT o.order_id
FROM orders o
LEFT JOIN payments p ON p.order_id = o.order_id
WHERE p.payment_id IS NULL;

-- 14. Data quality checks: duplicate emails (expected: no rows).
SELECT email, COUNT(*) AS duplicate_count
FROM customers
GROUP BY email
HAVING COUNT(*) > 1;

-- 15. Data quality checks: invalid stock (expected: no rows; CHECK constraint also protects it).
SELECT product_id, product_name, stock_quantity
FROM products
WHERE stock_quantity < 0;

-- 16. Monthly order count and order value.
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
       COUNT(DISTINCT o.order_id) AS order_count,
       SUM(oi.quantity * oi.unit_price) AS order_value
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY order_month;

-- 17. Transaction practice (safe demonstration; rolled back).
START TRANSACTION;
UPDATE products
SET stock_quantity = stock_quantity - 1
WHERE product_id = 1 AND stock_quantity >= 1;
SELECT product_id, product_name, stock_quantity
FROM products WHERE product_id = 1;
ROLLBACK;
-- Verify stock is restored after ROLLBACK.
SELECT product_id, product_name, stock_quantity
FROM products WHERE product_id = 1;
