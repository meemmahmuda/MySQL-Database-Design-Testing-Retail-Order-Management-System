-- =====================================================================
-- run_all.sql | Run EVERYTHING in order (MySQL CLI / MySQL Shell)
--   mysql -u root -p < sql/run_all.sql      (run from the project root)
-- In MySQL Workbench, open and execute each file one by one instead.
-- =====================================================================
SOURCE sql/01_schema.sql;
SOURCE sql/02_seed_data.sql;
SOURCE sql/03_programmability.sql;
SOURCE tests/00_test_framework.sql;
SOURCE tests/01_constraint_tests.sql;
SOURCE tests/02_data_integrity_tests.sql;
SOURCE tests/03_business_logic_tests.sql;
SOURCE tests/04_test_report.sql;
