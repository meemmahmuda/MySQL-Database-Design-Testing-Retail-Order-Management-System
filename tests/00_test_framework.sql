-- =====================================================================
-- 00_test_framework.sql | Tiny SQL test framework (results table + asserts)
-- Run AFTER 03_programmability.sql, BEFORE any other test file
-- =====================================================================
USE ecommerce_db;

DROP TABLE IF EXISTS test_results;
-- MyISAM on purpose: it is NON-transactional, so test results survive the
-- ROLLBACK that each test file uses to clean up its test data.
CREATE TABLE test_results (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    test_id     VARCHAR(20)  NOT NULL,
    category    VARCHAR(30)  NOT NULL,
    description VARCHAR(255) NOT NULL,
    expected    VARCHAR(100) NOT NULL,
    actual      VARCHAR(255),
    status      ENUM('PASS','FAIL') NOT NULL,
    run_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=MyISAM;

DELIMITER $$

-- PASS if the given SQL statement raises an error (negative test)
DROP PROCEDURE IF EXISTS sp_assert_error$$
CREATE PROCEDURE sp_assert_error(IN p_id VARCHAR(20), IN p_cat VARCHAR(30),
                                 IN p_desc VARCHAR(255), IN p_sql TEXT)
BEGIN
    DECLARE v_failed BOOLEAN DEFAULT FALSE;
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION, SQLWARNING
    BEGIN
        GET DIAGNOSTICS CONDITION 1 @tf_err = MESSAGE_TEXT;
        SET v_failed = TRUE;
    END;

    SET @tf_err = NULL;
    SET @tf_sql = p_sql;
    PREPARE tf_stmt FROM @tf_sql;
    EXECUTE tf_stmt;
    DEALLOCATE PREPARE tf_stmt;

    INSERT INTO test_results (test_id, category, description, expected, actual, status)
    VALUES (p_id, p_cat, p_desc, 'ERROR',
            IF(v_failed, CONCAT('ERROR: ', LEFT(@tf_err, 230)), 'NO ERROR'),
            IF(v_failed, 'PASS', 'FAIL'));
END$$

-- PASS if the given SQL statement runs WITHOUT error (positive test)
DROP PROCEDURE IF EXISTS sp_assert_success$$
CREATE PROCEDURE sp_assert_success(IN p_id VARCHAR(20), IN p_cat VARCHAR(30),
                                   IN p_desc VARCHAR(255), IN p_sql TEXT)
BEGIN
    DECLARE v_failed BOOLEAN DEFAULT FALSE;
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION, SQLWARNING
    BEGIN
        GET DIAGNOSTICS CONDITION 1 @tf_err = MESSAGE_TEXT;
        SET v_failed = TRUE;
    END;

    SET @tf_err = NULL;
    SET @tf_sql = p_sql;
    PREPARE tf_stmt FROM @tf_sql;
    EXECUTE tf_stmt;
    DEALLOCATE PREPARE tf_stmt;

    INSERT INTO test_results (test_id, category, description, expected, actual, status)
    VALUES (p_id, p_cat, p_desc, 'SUCCESS',
            IF(v_failed, CONCAT('ERROR: ', LEFT(@tf_err, 230)), 'SUCCESS'),
            IF(v_failed, 'FAIL', 'PASS'));
END$$

-- PASS if a single-value query returns exactly the expected value
DROP PROCEDURE IF EXISTS sp_assert_equals$$
CREATE PROCEDURE sp_assert_equals(IN p_id VARCHAR(20), IN p_cat VARCHAR(30),
                                  IN p_desc VARCHAR(255), IN p_expected VARCHAR(100),
                                  IN p_query TEXT)
BEGIN
    SET @tf_actual = NULL;
    SET @tf_sql = CONCAT('SELECT CAST((', p_query, ') AS CHAR) INTO @tf_actual');
    PREPARE tf_stmt FROM @tf_sql;
    EXECUTE tf_stmt;
    DEALLOCATE PREPARE tf_stmt;

    INSERT INTO test_results (test_id, category, description, expected, actual, status)
    VALUES (p_id, p_cat, p_desc, p_expected, IFNULL(@tf_actual,'NULL'),
            IF(@tf_actual <=> p_expected, 'PASS', 'FAIL'));
END$$

DELIMITER ;
