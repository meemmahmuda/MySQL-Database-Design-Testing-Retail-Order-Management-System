-- =====================================================================
-- 02_seed_data.sql | Sample data | Run AFTER 01_schema.sql
-- NOTE: Run this BEFORE 03_programmability.sql so seed inserts do not
--       trigger stock deduction (stock values below are the baseline).
-- =====================================================================
USE ecommerce_db;

INSERT INTO customers (first_name,last_name,email,phone,city,status) VALUES
('Rahim','Uddin','rahim.uddin@example.com','01711000001','Dhaka','active'),
('Karima','Begum','karima.begum@example.com','01711000002','Chattogram','active'),
('Tanvir','Hasan','tanvir.hasan@example.com','01711000003','Sylhet','active'),
('Nusrat','Jahan','nusrat.jahan@example.com','01711000004','Dhaka','active'),
('Imran','Khan','imran.khan@example.com','01711000005','Rajshahi','active'),
('Sadia','Islam','sadia.islam@example.com','01711000006','Khulna','active'),
('Farhan','Ahmed','farhan.ahmed@example.com','01711000007','Dhaka','active'),
('Mitu','Akter','mitu.akter@example.com','01711000008','Barishal','active'),
('Jahid','Hossain','jahid.hossain@example.com','01711000009','Dhaka','inactive'),
('Rafi','Chowdhury','rafi.chowdhury@example.com','01711000010','Chattogram','blocked');

INSERT INTO categories (category_id,name,parent_id) VALUES
(1,'Electronics',NULL),(2,'Books',NULL),(3,'Clothing',NULL),
(4,'Home & Kitchen',NULL),(5,'Sports',NULL),(6,'Smartphones',1);

INSERT INTO products (product_id,category_id,sku,name,price,stock_qty,is_active) VALUES
(1,1,'SKU-EL-001','Wireless Mouse',1200.00,50,1),
(2,1,'SKU-EL-002','Bluetooth Headphones',3500.00,30,1),
(3,6,'SKU-EL-003','Smartphone X1',25000.00,15,1),
(4,2,'SKU-BK-001','SQL Basics',650.00,100,1),
(5,2,'SKU-BK-002','Database Testing Guide',900.00,60,1),
(6,3,'SKU-CL-001','Cotton T-Shirt',450.00,200,1),
(7,3,'SKU-CL-002','Denim Jeans',1800.00,80,1),
(8,4,'SKU-HK-001','Rice Cooker',2800.00,25,1),
(9,4,'SKU-HK-002','Electric Kettle',1500.00,8,1),
(10,5,'SKU-SP-001','Football',1100.00,40,1),
(11,5,'SKU-SP-002','Yoga Mat',800.00,5,1),
(12,1,'SKU-EL-099','Old Keyboard (discontinued)',500.00,0,0);

INSERT INTO orders (order_id,customer_id,order_date,status) VALUES
(1,1,'2026-01-05 10:15:00','delivered'),
(2,2,'2026-01-12 14:30:00','delivered'),
(3,3,'2026-02-03 09:00:00','shipped'),
(4,4,'2026-02-10 18:45:00','paid'),
(5,1,'2026-02-15 11:20:00','pending'),
(6,5,'2026-02-18 16:10:00','cancelled'),
(7,6,'2026-03-01 12:00:00','delivered'),
(8,7,'2026-03-05 20:30:00','paid'),
(9,2,'2026-03-09 08:50:00','pending'),
(10,8,'2026-03-12 13:15:00','delivered');

INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES
(1,1,2,1200.00),(1,4,1,650.00),
(2,3,1,25000.00),
(3,2,1,3500.00),(3,6,3,450.00),
(4,8,1,2800.00),(4,9,2,1500.00),
(5,5,2,900.00),
(6,7,1,1800.00),
(7,10,2,1100.00),(7,11,1,800.00),
(8,4,3,650.00),(8,5,1,900.00),
(9,6,4,450.00),
(10,2,2,3500.00),(10,1,1,1200.00);

-- Derive order totals from line items
UPDATE orders o
SET total_amount = (SELECT COALESCE(SUM(quantity*unit_price),0)
                    FROM order_items WHERE order_id = o.order_id);

-- Payments only for paid / shipped / delivered orders
INSERT INTO payments (order_id,amount,method,status,paid_at)
SELECT order_id, total_amount,
       ELT(1 + MOD(order_id,4), 'card','bkash','nagad','cod'),
       'success', order_date
FROM orders WHERE status IN ('paid','shipped','delivered');
