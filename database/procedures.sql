-- ============================================================
-- Pharmacy Management System - Stored Procedures & Cursors
-- MySQL 5.5 Compatible Version
-- ============================================================
USE pharmacy_db;

DELIMITER $$

-- Procedure 1: add_drug
CREATE PROCEDURE add_drug(
    IN p_barcode         VARCHAR(50),
    IN p_name            VARCHAR(150),
    IN p_type            VARCHAR(80),
    IN p_dose            VARCHAR(50),
    IN p_company         VARCHAR(150),
    IN p_prod_date       DATE,
    IN p_exp_date        DATE,
    IN p_quantity        INT,
    IN p_cost_price      DECIMAL(10,2),
    IN p_selling_price   DECIMAL(10,2),
    IN p_place           VARCHAR(100),
    OUT p_result         VARCHAR(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'ERROR: Could not add drug. Transaction rolled back.';
    END;

    START TRANSACTION;

    IF p_exp_date <= p_prod_date THEN
        ROLLBACK;
        SET p_result = 'ERROR: Expiration date must be after production date.';
    ELSE
        INSERT INTO DRUGS (barcode, name, type, dose, company_name, production_date,
                           expiration_date, quantity, cost_price, selling_price, place)
        VALUES (p_barcode, p_name, p_type, p_dose, p_company, p_prod_date,
                p_exp_date, p_quantity, p_cost_price, p_selling_price, p_place);

        COMMIT;
        SET p_result = 'SUCCESS: Drug added successfully.';
    END IF;
END$$

-- Procedure 2: purchase_drug
CREATE PROCEDURE purchase_drug(
    IN p_barcode      VARCHAR(50),
    IN p_drug_name    VARCHAR(150),
    IN p_quantity     INT,
    IN p_cost_price   DECIMAL(10,2),
    IN p_company      VARCHAR(150),
    IN p_user_id      INT,
    OUT p_result      VARCHAR(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'ERROR: Purchase failed. Transaction rolled back.';
    END;

    START TRANSACTION;

    IF NOT EXISTS (SELECT 1 FROM DRUGS WHERE barcode = p_barcode) THEN
        ROLLBACK;
        SET p_result = 'ERROR: Drug with that barcode does not exist.';
    ELSEIF p_quantity <= 0 THEN
        ROLLBACK;
        SET p_result = 'ERROR: Quantity must be greater than zero.';
    ELSE
        INSERT INTO PURCHASE (barcode, drug_name, quantity, cost_price, total_amount, company_name, purchase_date, user_id)
        VALUES (p_barcode, p_drug_name, p_quantity, p_cost_price, p_quantity * p_cost_price, p_company, CURRENT_DATE(), p_user_id);

        COMMIT;
        SET p_result = 'SUCCESS: Purchase recorded and stock updated.';
    END IF;
END$$

-- Procedure 3: sell_medicine
CREATE PROCEDURE sell_medicine(
    IN p_barcode    VARCHAR(50),
    IN p_quantity   INT,
    IN p_user_id    INT,
    OUT p_result    VARCHAR(200)
)
BEGIN
    DECLARE v_name          VARCHAR(150);
    DECLARE v_type          VARCHAR(80);
    DECLARE v_dose          VARCHAR(50);
    DECLARE v_selling_price DECIMAL(10,2);
    DECLARE v_stock         INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'ERROR: Sale failed. Transaction rolled back.';
    END;

    START TRANSACTION;

    SELECT name, type, dose, selling_price, quantity
    INTO v_name, v_type, v_dose, v_selling_price, v_stock
    FROM DRUGS
    WHERE barcode = p_barcode
    FOR UPDATE;

    IF v_name IS NULL THEN
        ROLLBACK;
        SET p_result = 'ERROR: Drug not found.';
    ELSEIF v_stock < p_quantity THEN
        ROLLBACK;
        SET p_result = CONCAT('ERROR: Insufficient stock. Available: ', v_stock);
    ELSE
        INSERT INTO SALES (barcode, name, type, dose, quantity, price, amount, date, user_id)
        VALUES (p_barcode, v_name, v_type, v_dose, p_quantity, v_selling_price, p_quantity * v_selling_price, CURRENT_DATE(), p_user_id);

        COMMIT;
        SET p_result = CONCAT('SUCCESS: Sold ', p_quantity, ' units of ', v_name,
                              '. Total: Rs ', FORMAT(p_quantity * v_selling_price, 2));
    END IF;
END$$

-- Procedure 4: update_drug_stock
CREATE PROCEDURE update_drug_stock(
    IN p_barcode       VARCHAR(50),
    IN p_quantity      INT,
    IN p_selling_price DECIMAL(10,2),
    OUT p_result       VARCHAR(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'ERROR: Update failed.';
    END;

    START TRANSACTION;

    UPDATE DRUGS
    SET quantity      = p_quantity,
        selling_price = p_selling_price
    WHERE barcode = p_barcode;

    IF ROW_COUNT() = 0 THEN
        ROLLBACK;
        SET p_result = 'ERROR: Drug not found.';
    ELSE
        COMMIT;
        SET p_result = 'SUCCESS: Drug updated.';
    END IF;
END$$

-- Procedure 5: send_message
CREATE PROCEDURE send_message(
    IN p_from    INT,
    IN p_to      INT,
    IN p_text    TEXT,
    OUT p_result VARCHAR(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'ERROR: Message not sent.';
    END;

    START TRANSACTION;

    INSERT INTO MESSAGE_HISTORY (message_from, message_to, message_text, time, date)
    VALUES (p_from, p_to, p_text, CURRENT_TIME(), CURRENT_DATE());

    COMMIT;
    SET p_result = 'SUCCESS: Message sent.';
END$$

-- Procedure 6: generate_daily_sales_report (uses CURSOR)
CREATE PROCEDURE generate_daily_sales_report(
    IN  p_date       DATE,
    OUT p_report     TEXT
)
BEGIN
    DECLARE done         INT DEFAULT FALSE;
    DECLARE v_drug_name  VARCHAR(150);
    DECLARE v_barcode    VARCHAR(50);
    DECLARE v_quantity   INT;
    DECLARE v_amount     DECIMAL(12,2);
    DECLARE v_user       VARCHAR(100);
    DECLARE v_line       TEXT DEFAULT '';
    DECLARE v_total      DECIMAL(14,2) DEFAULT 0;
    DECLARE v_count      INT DEFAULT 0;

    DECLARE sales_cursor CURSOR FOR
        SELECT name, barcode, quantity, amount, user_name
        FROM HISTORY_SALES
        WHERE date = p_date;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    SET p_report = CONCAT('=== Daily Sales Report: ', p_date, ' ===\n');

    OPEN sales_cursor;

    read_loop: LOOP
        FETCH sales_cursor INTO v_drug_name, v_barcode, v_quantity, v_amount, v_user;
        IF done THEN
            LEAVE read_loop;
        END IF;

        SET v_count  = v_count + 1;
        SET v_total  = v_total + v_amount;
        SET v_line   = CONCAT(v_count, '. ', v_drug_name, ' [', v_barcode, '] | Qty: ', v_quantity,
                              ' | Amount: Rs ', FORMAT(v_amount, 2), ' | By: ', v_user, '\n');
        SET p_report = CONCAT(p_report, v_line);
    END LOOP;

    CLOSE sales_cursor;

    SET p_report = CONCAT(p_report, '\nTotal Sales: Rs ', FORMAT(v_total, 2),
                          ' | Transactions: ', v_count);
END$$

DELIMITER ;
