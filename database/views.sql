-- ============================================================
-- Pharmacy Management System - Views
-- ============================================================
USE pharmacy_db;

-- View 1: Available drugs with stock > 0
CREATE OR REPLACE VIEW available_drugs_view AS
SELECT
    d.barcode,
    d.name,
    d.type,
    d.dose,
    d.company_name,
    d.quantity,
    d.selling_price,
    d.expiration_date,
    c.phone AS company_phone
FROM DRUGS d
LEFT JOIN COMPANY c ON d.company_name = c.name
WHERE d.quantity > 0
  AND d.expiration_date > CURRENT_DATE;

-- View 2: Sales summary per drug
CREATE OR REPLACE VIEW sales_summary_view AS
SELECT
    s.barcode,
    s.name AS drug_name,
    SUM(s.quantity) AS total_qty_sold,
    SUM(s.amount)   AS total_revenue,
    COUNT(s.sale_id) AS num_transactions
FROM SALES s
GROUP BY s.barcode, s.name;

-- View 3: Expiring drugs (within next 90 days)
CREATE OR REPLACE VIEW near_expiry_view AS
SELECT
    d.barcode,
    d.name,
    d.company_name,
    d.quantity,
    d.expiration_date,
    DATEDIFF(d.expiration_date, CURRENT_DATE) AS days_to_expiry
FROM DRUGS d
WHERE d.expiration_date BETWEEN CURRENT_DATE AND DATE_ADD(CURRENT_DATE, INTERVAL 90 DAY)
  AND d.quantity > 0;

-- View 4: Sales history with user names (INNER JOIN + LEFT JOIN demo)
CREATE OR REPLACE VIEW sales_history_view AS
SELECT
    hs.history_id,
    hs.name        AS drug_name,
    hs.barcode,
    hs.date,
    hs.time,
    hs.quantity,
    hs.price,
    hs.amount,
    hs.dose,
    hs.type,
    hs.user_name,
    d.company_name
FROM HISTORY_SALES hs
INNER JOIN DRUGS d ON hs.barcode = d.barcode;

-- View 5: Purchase history with company details (RIGHT JOIN demo)
CREATE OR REPLACE VIEW purchase_history_view AS
SELECT
    c.name         AS company_name,
    c.phone        AS company_phone,
    p.purchase_id,
    p.drug_name,
    p.barcode,
    p.quantity,
    p.cost_price,
    p.total_amount,
    p.purchase_date
FROM COMPANY c
RIGHT JOIN PURCHASE p ON c.name = p.company_name;
