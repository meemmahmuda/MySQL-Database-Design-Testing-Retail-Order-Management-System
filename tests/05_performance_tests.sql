-- =====================================================================
-- 05_performance_tests.sql | Index performance demo (EXPLAIN before/after)
-- Generates 100,000 rows in a throw-away table, then compares plans.
-- =====================================================================
USE ecommerce_db;
SET SESSION cte_max_recursion_depth = 100000;

DROP TABLE IF EXISTS perf_orders;
CREATE TABLE perf_orders (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date  DATE NOT NULL,
    amount      DECIMAL(10,2) NOT NULL
) ENGINE=InnoDB;

INSERT INTO perf_orders (customer_id, order_date, amount)
WITH RECURSIVE seq AS (
    SELECT 1 AS n UNION ALL SELECT n + 1 FROM seq WHERE n < 100000
)
SELECT 1 + FLOOR(RAND()*1000),
       DATE_ADD('2025-01-01', INTERVAL FLOOR(RAND()*730) DAY),
       ROUND(100 + RAND()*9900, 2)
FROM seq;

SELECT COUNT(*) AS rows_generated FROM perf_orders;

-- BEFORE: no index on customer_id  -> expect type = ALL (full table scan)
EXPLAIN SELECT * FROM perf_orders WHERE customer_id = 500;
EXPLAIN ANALYZE SELECT * FROM perf_orders WHERE customer_id = 500;

CREATE INDEX idx_perf_customer ON perf_orders (customer_id);

-- AFTER: index added -> expect type = ref, far fewer rows examined
EXPLAIN SELECT * FROM perf_orders WHERE customer_id = 500;
EXPLAIN ANALYZE SELECT * FROM perf_orders WHERE customer_id = 500;

-- Cleanup
DROP TABLE perf_orders;
