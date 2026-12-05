-- =====================================================================
-- 04_test_report.sql | Summary report of all executed tests
-- =====================================================================
USE ecommerce_db;

-- 1) Overall summary
SELECT COUNT(*)                         AS total_tests,
       SUM(status = 'PASS')             AS passed,
       SUM(status = 'FAIL')             AS failed,
       CONCAT(ROUND(100*SUM(status='PASS')/COUNT(*),1),'%') AS pass_rate
FROM test_results;

-- 2) Summary by category
SELECT category, COUNT(*) AS total, SUM(status='PASS') AS passed, SUM(status='FAIL') AS failed
FROM test_results GROUP BY category ORDER BY category;

-- 3) Failed tests only (should be empty)
SELECT test_id, description, expected, actual FROM test_results WHERE status = 'FAIL';

-- 4) Full detail
SELECT test_id, category, description, expected, actual, status FROM test_results ORDER BY id;
