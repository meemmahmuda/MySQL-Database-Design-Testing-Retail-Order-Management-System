-- =====================================================================
-- 03_programmability.sql | Views, Triggers, Stored Procedures
-- Run AFTER 02_seed_data.sql
-- =====================================================================
USE ecommerce_db;

-- ============================ VIEWS ==================================
CREATE OR REPLACE VIEW vw_order_summary AS
SELECT o.order_id,
       o.order_date,
       CONCAT(c.first_name,' ',c.last_name) AS customer_name,
       o.status                             AS order_status,
       COUNT(oi.order_item_id)              AS line_items,
       COALESCE(SUM(oi.quantity),0)         AS total_units,
       o.total_amount,
       COALESCE((SELECT SUM(p.amount) FROM payments p
                 WHERE p.order_id = o.order_id AND p.status = 'success'),0) AS paid_amount
FROM orders o
JOIN customers c         ON c.customer_id = o.customer_id
LEFT JOIN order_items oi ON oi.order_id   = o.order_id
GROUP BY o.order_id, o.order_date, c.first_name, c.last_name, o.status, o.total_amount;

CREATE OR REPLACE VIEW vw_low_stock AS
SELECT product_id, sku, name, stock_qty
FROM products
WHERE is_active = 1 AND stock_qty <= 10;

CREATE OR REPLACE VIEW vw_customer_sales AS
SELECT c.customer_id,
       CONCAT(c.first_name,' ',c.last_name) AS customer_name,
       c.city,
       COUNT(o.order_id)                    AS orders_count,
       COALESCE(SUM(o.total_amount),0)      AS lifetime_value
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id AND o.status <> 'cancelled'
GROUP BY c.customer_id, c.first_name, c.last_name, c.city;

-- ============================ TRIGGERS ===============================
DELIMITER $$

DROP TRIGGER IF EXISTS trg_order_items_before_insert$$
CREATE TRIGGER trg_order_items_before_insert
BEFORE INSERT ON order_items FOR EACH ROW
BEGIN
    DECLARE v_stock  INT;
    DECLARE v_active TINYINT(1);

    SELECT stock_qty, is_active INTO v_stock, v_active
    FROM products WHERE product_id = NEW.product_id;

    IF v_active = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product is inactive and cannot be ordered';
    END IF;
    IF v_stock < NEW.quantity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient stock for this product';
    END IF;
END$$

DROP TRIGGER IF EXISTS trg_order_items_after_insert$$
CREATE TRIGGER trg_order_items_after_insert
AFTER INSERT ON order_items FOR EACH ROW
BEGIN
    UPDATE products
       SET stock_qty = stock_qty - NEW.quantity
     WHERE product_id = NEW.product_id;

    UPDATE orders
       SET total_amount = (SELECT COALESCE(SUM(quantity*unit_price),0)
                           FROM order_items WHERE order_id = NEW.order_id)
     WHERE order_id = NEW.order_id;

    INSERT INTO stock_log (product_id, change_qty, reason, ref_order_id)
    VALUES (NEW.product_id, -NEW.quantity, 'ORDER', NEW.order_id);
END$$

-- ========================= STORED PROCEDURES =========================
DROP PROCEDURE IF EXISTS sp_cancel_order$$
CREATE PROCEDURE sp_cancel_order(IN p_order_id INT UNSIGNED)
BEGIN
    DECLARE v_status VARCHAR(20) DEFAULT NULL;

    SELECT status INTO v_status FROM orders WHERE order_id = p_order_id;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Order not found';
    ELSEIF v_status = 'cancelled' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Order is already cancelled';
    ELSEIF v_status IN ('shipped','delivered') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Shipped or delivered orders cannot be cancelled';
    ELSE
        UPDATE products p
          JOIN order_items oi ON oi.product_id = p.product_id
           SET p.stock_qty = p.stock_qty + oi.quantity
         WHERE oi.order_id = p_order_id;

        INSERT INTO stock_log (product_id, change_qty, reason, ref_order_id)
        SELECT product_id, quantity, 'CANCEL', order_id
          FROM order_items WHERE order_id = p_order_id;

        UPDATE orders SET status = 'cancelled' WHERE order_id = p_order_id;
    END IF;
END$$

DELIMITER ;
