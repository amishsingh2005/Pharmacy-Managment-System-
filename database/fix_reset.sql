-- ============================================================
-- FIX SCRIPT: Reset pharmacy_db (MySQL 5.5 compatible)
-- Run via: mysql -u root -padmin < database/fix_reset.sql
-- ============================================================

DROP DATABASE IF EXISTS pharmacy_db;
CREATE DATABASE pharmacy_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE pharmacy_db;

CREATE TABLE USERS (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    password    VARCHAR(255) NOT NULL,
    salary      DECIMAL(10,2),
    phone       VARCHAR(20) UNIQUE NOT NULL,
    dob         DATE,
    gender      ENUM('Male','Female','Other') NOT NULL,
    address     VARCHAR(255),
    role        ENUM('admin','pharmacist') NOT NULL DEFAULT 'pharmacist',
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE LOGIN (
    login_id    INT AUTO_INCREMENT PRIMARY KEY,
    user_id     INT NOT NULL,
    date        DATE NOT NULL,
    time        TIME NOT NULL,
    type        ENUM('login','logout') NOT NULL DEFAULT 'login',
    FOREIGN KEY (user_id) REFERENCES USERS(id) ON DELETE CASCADE
);

CREATE TABLE COMPANY (
    company_id  INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(150) NOT NULL UNIQUE,
    address     VARCHAR(255),
    phone       VARCHAR(20) NOT NULL
);

CREATE TABLE DRUGS (
    barcode         VARCHAR(50) PRIMARY KEY,
    name            VARCHAR(150) NOT NULL,
    type            VARCHAR(80) NOT NULL,
    dose            VARCHAR(50),
    company_name    VARCHAR(150) NOT NULL,
    production_date DATE NOT NULL,
    expiration_date DATE NOT NULL,
    quantity        INT NOT NULL DEFAULT 0,
    cost_price      DECIMAL(10,2) NOT NULL,
    selling_price   DECIMAL(10,2) NOT NULL,
    place           VARCHAR(100),
    FOREIGN KEY (company_name) REFERENCES COMPANY(name) ON UPDATE CASCADE
);

CREATE TABLE PURCHASE (
    purchase_id     INT AUTO_INCREMENT PRIMARY KEY,
    barcode         VARCHAR(50) NOT NULL,
    drug_name       VARCHAR(150) NOT NULL,
    quantity        INT NOT NULL,
    cost_price      DECIMAL(10,2) NOT NULL,
    total_amount    DECIMAL(12,2),
    company_name    VARCHAR(150) NOT NULL,
    purchase_date   DATE NOT NULL,
    user_id         INT,
    FOREIGN KEY (barcode)      REFERENCES DRUGS(barcode) ON DELETE RESTRICT,
    FOREIGN KEY (company_name) REFERENCES COMPANY(name)  ON UPDATE CASCADE,
    FOREIGN KEY (user_id)      REFERENCES USERS(id)      ON DELETE SET NULL
);

CREATE TABLE SALES (
    sale_id     INT AUTO_INCREMENT PRIMARY KEY,
    barcode     VARCHAR(50) NOT NULL,
    name        VARCHAR(150) NOT NULL,
    type        VARCHAR(80),
    dose        VARCHAR(50),
    quantity    INT NOT NULL,
    price       DECIMAL(10,2) NOT NULL,
    date        DATE NOT NULL,
    amount      DECIMAL(12,2),
    user_id     INT,
    FOREIGN KEY (barcode)  REFERENCES DRUGS(barcode) ON DELETE RESTRICT,
    FOREIGN KEY (user_id)  REFERENCES USERS(id)      ON DELETE SET NULL
);

CREATE TABLE HISTORY_SALES (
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

CREATE TABLE EXPIRY (
    expiry_id           INT AUTO_INCREMENT PRIMARY KEY,
    product_name        VARCHAR(150) NOT NULL,
    product_code        VARCHAR(50)  NOT NULL,
    quantity_remaining  INT          NOT NULL,
    date_of_expiry      DATE         NOT NULL,
    flagged_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_code) REFERENCES DRUGS(barcode) ON DELETE CASCADE
);

CREATE TABLE MESSAGE_HISTORY (
    message_id      INT AUTO_INCREMENT PRIMARY KEY,
    message_from    INT NOT NULL,
    message_to      INT NOT NULL,
    message_text    TEXT NOT NULL,
    time            TIME NOT NULL,
    date            DATE NOT NULL,
    FOREIGN KEY (message_from) REFERENCES USERS(id) ON DELETE CASCADE,
    FOREIGN KEY (message_to)   REFERENCES USERS(id) ON DELETE CASCADE
);

-- Default admin (phone: 9999999999, password: admin123)
INSERT INTO USERS (name, password, salary, phone, dob, gender, address, role)
VALUES (
    'Admin User',
    '$2b$10$VzF0/4pIL4y9EQxwp.TUPeqYKYYcFpA4ICKEEoGrROaG.u5gWkZRm',
    50000.00, '9999999999', '1990-01-01', 'Male', 'Pharmacy HQ', 'admin'
);

INSERT INTO COMPANY (name, address, phone) VALUES
('Sun Pharma',    'Mumbai, Maharashtra',  '022-40787777'),
('Cipla Ltd',     'Mumbai, Maharashtra',  '022-25827660'),
('Dr Reddys Lab', 'Hyderabad, Telangana', '040-49002900'),
('Lupin Limited', 'Mumbai, Maharashtra',  '022-66402222'),
('Ranbaxy India', 'Gurgaon, Haryana',     '0124-4135000');

SELECT 'Database reset complete!' AS Status;
DESCRIBE USERS;
SELECT id, name, phone, role FROM USERS;
