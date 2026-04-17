-- ============================================================
-- Pharmacy Management System - Triggers
-- MySQL 5.5 Compatible Version
-- (MySQL 5.5 does NOT allow multiple triggers with same event+time)
-- ============================================================
USE pharmacy_db;

DELIMITER $$

-- Trigger 1: AFTER INSERT ON SALES
-- Combines: stock deduction + HISTORY_SALES insert
CREATE TRIGGER after_sale_insert
AFTER INSERT ON SALES
FOR EACH ROW
BEGIN
    DECLARE v_username VARCHAR(100);
    DECLARE v_dose     VARCHAR(50);
    DECLARE v_type     VARCHAR(80);

    -- Deduct stock
    UPDATE DRUGS
    SET quantity = quantity - NEW.quantity
    WHERE barcode = NEW.barcode;

    -- Log to HISTORY_SALES
    SELECT name INTO v_username FROM USERS WHERE id = NEW.user_id LIMIT 1;
    SELECT dose, type INTO v_dose, v_type FROM DRUGS WHERE barcode = NEW.barcode LIMIT 1;

    INSERT INTO HISTORY_SALES (name, barcode, time, date, amount, price, quantity, dose, user_name, type)
    VALUES (
        NEW.name,
        NEW.barcode,
        CURRENT_TIME(),
        NEW.date,
        NEW.amount,
        NEW.price,
        NEW.quantity,
        v_dose,
        IFNULL(v_username, 'Unknown'),
        v_type
    );
END$$

-- Trigger 2: AFTER DELETE ON SALES (restore stock on refund)
CREATE TRIGGER after_sale_delete
AFTER DELETE ON SALES
FOR EACH ROW
BEGIN
    UPDATE DRUGS
    SET quantity = quantity + OLD.quantity
    WHERE barcode = OLD.barcode;
END$$

-- Trigger 3: AFTER INSERT ON PURCHASE (increase stock)
CREATE TRIGGER after_purchase_insert
AFTER INSERT ON PURCHASE
FOR EACH ROW
BEGIN
    UPDATE DRUGS
    SET quantity = quantity + NEW.quantity
    WHERE barcode = NEW.barcode;
END$$

-- Trigger 4: AFTER INSERT ON DRUGS (flag near-expiry)
CREATE TRIGGER check_expiry_on_insert
AFTER INSERT ON DRUGS
FOR EACH ROW
BEGIN
    IF DATEDIFF(NEW.expiration_date, CURRENT_DATE()) <= 90 AND NEW.quantity > 0 THEN
        INSERT IGNORE INTO EXPIRY (product_name, product_code, quantity_remaining, date_of_expiry)
        VALUES (NEW.name, NEW.barcode, NEW.quantity, NEW.expiration_date);
    END IF;
END$$

-- Trigger 5: AFTER UPDATE ON DRUGS (flag near-expiry)
CREATE TRIGGER check_expiry_on_update
AFTER UPDATE ON DRUGS
FOR EACH ROW
BEGIN
    IF DATEDIFF(NEW.expiration_date, CURRENT_DATE()) <= 90 AND NEW.quantity > 0 THEN
        INSERT INTO EXPIRY (product_name, product_code, quantity_remaining, date_of_expiry)
        VALUES (NEW.name, NEW.barcode, NEW.quantity, NEW.expiration_date)
        ON DUPLICATE KEY UPDATE
            quantity_remaining = NEW.quantity,
            date_of_expiry     = NEW.expiration_date;
    END IF;
END$$

DELIMITER ;

SELECT 'Triggers created successfully!' AS Status;
