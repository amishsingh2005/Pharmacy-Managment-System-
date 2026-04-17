-- ============================================================
-- Pharmacy Management System - Database Schema
-- Demonstrates: PK, FK, NOT NULL, UNIQUE, CHECK constraints
-- Normalized to 3NF
-- ============================================================

CREATE DATABASE IF NOT EXISTS pharmacy_db;
USE pharmacy_db;

-- ============================================================
-- TABLE: USERS
-- ============================================================
CREATE TABLE IF NOT EXISTS USERS (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    password    VARCHAR(255) NOT NULL,
    salary      DECIMAL(10,2) CHECK (salary >= 0),
    phone       VARCHAR(20) UNIQUE NOT NULL,
    dob         DATE,
    gender      ENUM('Male','Female','Other') NOT NULL,
    address     VARCHAR(255),
    role        ENUM('admin','pharmacist') NOT NULL DEFAULT 'pharmacist',
    created_at  DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE: LOGIN  (tracks login sessions)
-- ============================================================
CREATE TABLE IF NOT EXISTS LOGIN (
    login_id    INT AUTO_INCREMENT PRIMARY KEY,
    user_id     INT NOT NULL,
    date        DATE NOT NULL,
    time        TIME NOT NULL,
    type        ENUM('login','logout') NOT NULL DEFAULT 'login',
    FOREIGN KEY (user_id) REFERENCES USERS(id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: COMPANY  (supplier companies)
-- ============================================================
CREATE TABLE IF NOT EXISTS COMPANY (
    company_id  INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(150) NOT NULL UNIQUE,
    address     VARCHAR(255),
    phone       VARCHAR(20) NOT NULL
);

-- ============================================================
-- TABLE: DRUGS
-- ============================================================
CREATE TABLE IF NOT EXISTS DRUGS (
    barcode         VARCHAR(50) PRIMARY KEY,
    name            VARCHAR(150) NOT NULL,
    type            VARCHAR(80) NOT NULL,
    dose            VARCHAR(50),
    company_name    VARCHAR(150) NOT NULL,
    production_date DATE NOT NULL,
    expiration_date DATE NOT NULL,
    quantity        INT NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    cost_price      DECIMAL(10,2) NOT NULL CHECK (cost_price >= 0),
    selling_price   DECIMAL(10,2) NOT NULL CHECK (selling_price >= 0),
    place           VARCHAR(100),
    FOREIGN KEY (company_name) REFERENCES COMPANY(name) ON UPDATE CASCADE
);

-- ============================================================
-- TABLE: PURCHASE
-- ============================================================
CREATE TABLE IF NOT EXISTS PURCHASE (
    purchase_id     INT AUTO_INCREMENT PRIMARY KEY,
    barcode         VARCHAR(50) NOT NULL,
    drug_name       VARCHAR(150) NOT NULL,
    quantity        INT NOT NULL CHECK (quantity > 0),
    cost_price      DECIMAL(10,2) NOT NULL,
    total_amount    DECIMAL(12,2) GENERATED ALWAYS AS (quantity * cost_price) STORED,
    company_name    VARCHAR(150) NOT NULL,
    purchase_date   DATE NOT NULL DEFAULT (CURRENT_DATE),
    user_id         INT,
    FOREIGN KEY (barcode)      REFERENCES DRUGS(barcode) ON DELETE RESTRICT,
    FOREIGN KEY (company_name) REFERENCES COMPANY(name)  ON UPDATE CASCADE,
    FOREIGN KEY (user_id)      REFERENCES USERS(id)      ON DELETE SET NULL
);

-- ============================================================
-- TABLE: SALES
-- ============================================================
CREATE TABLE IF NOT EXISTS SALES (
    sale_id     INT AUTO_INCREMENT PRIMARY KEY,
    barcode     VARCHAR(50) NOT NULL,
    name        VARCHAR(150) NOT NULL,
    type        VARCHAR(80),
    dose        VARCHAR(50),
    quantity    INT NOT NULL CHECK (quantity > 0),
    price       DECIMAL(10,2) NOT NULL,
    date        DATE NOT NULL DEFAULT (CURRENT_DATE),
    amount      DECIMAL(12,2) GENERATED ALWAYS AS (quantity * price) STORED,
    user_id     INT,
    FOREIGN KEY (barcode)  REFERENCES DRUGS(barcode) ON DELETE RESTRICT,
    FOREIGN KEY (user_id)  REFERENCES USERS(id)      ON DELETE SET NULL
);

-- ============================================================
-- TABLE: HISTORY_SALES  (permanent flattened sales record)
-- ============================================================
CREATE TABLE IF NOT EXISTS HISTORY_SALES (
    history_id  INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(150) NOT NULL,
    barcode     VARCHAR(50)  NOT NULL,
    time        TIME         NOT NULL,
    date        DATE         NOT NULL,
    amount      DECIMAL(12,2) NOT NULL,
    price       DECIMAL(10,2) NOT NULL,
    quantity    INT           NOT NULL,
    dose        VARCHAR(50),
    user_name   VARCHAR(100)  NOT NULL,
    type        VARCHAR(80)
);

-- ============================================================
-- TABLE: EXPIRY
-- ============================================================
CREATE TABLE IF NOT EXISTS EXPIRY (
    expiry_id           INT AUTO_INCREMENT PRIMARY KEY,
    product_name        VARCHAR(150) NOT NULL,
    product_code        VARCHAR(50)  NOT NULL,
    quantity_remaining  INT          NOT NULL CHECK (quantity_remaining >= 0),
    date_of_expiry      DATE         NOT NULL,
    flagged_at          DATETIME     DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_code) REFERENCES DRUGS(barcode) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: MESSAGE_HISTORY
-- ============================================================
CREATE TABLE IF NOT EXISTS MESSAGE_HISTORY (
    message_id      INT AUTO_INCREMENT PRIMARY KEY,
    message_from    INT NOT NULL,
    message_to      INT NOT NULL,
    message_text    TEXT NOT NULL,
    time            TIME NOT NULL DEFAULT (CURRENT_TIME),
    date            DATE NOT NULL DEFAULT (CURRENT_DATE),
    FOREIGN KEY (message_from) REFERENCES USERS(id) ON DELETE CASCADE,
    FOREIGN KEY (message_to)   REFERENCES USERS(id) ON DELETE CASCADE
);

-- ============================================================
-- DEFAULT ADMIN USER  (password: admin123)
-- ============================================================
INSERT IGNORE INTO USERS (name, password, salary, phone, dob, gender, address, role)
VALUES ('Admin User', '$2b$10$PVjhqEZS0L9k..SJugm1GOmEgOtiQu2SY2rEv2QqFfooCdtYekWd.', 50000.00, '9999999999', '1990-01-01', 'Male', 'Pharmacy HQ', 'admin');
-- Password is: admin123

-- ============================================================
-- SAMPLE COMPANIES
-- ============================================================
INSERT IGNORE INTO COMPANY (name, address, phone) VALUES
('Sun Pharma',     'Mumbai, Maharashtra',   '022-40787777'),
('Cipla Ltd',      'Mumbai, Maharashtra',   '022-25827660'),
('Dr Reddys Lab',  'Hyderabad, Telangana',  '040-49002900'),
('Lupin Limited',  'Mumbai, Maharashtra',   '022-66402222'),
('Ranbaxy India',  'Gurgaon, Haryana',      '0124-4135000');
