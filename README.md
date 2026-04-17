# 💊 PharmaCare – Pharmacy Management System

A **fully functional Pharmacy Management System** built with Node.js (Express), MySQL, and Vanilla HTML/CSS/JS. Demonstrates advanced DBMS concepts including stored procedures, triggers, cursors, transactions, views, and joins.

---

## 📋 Technology Stack

| Layer     | Technology                                    |
| --------- | --------------------------------------------- |
| Frontend  | HTML5, CSS3, Vanilla JavaScript, Font Awesome |
| Backend   | Node.js v18+, Express.js                      |
| Database  | MySQL 8.0 (via MySQL Workbench)               |
| Auth      | JWT (jsonwebtoken), bcrypt                    |
| DB Driver | mysql2 (promise-based)                        |

---

## 🌟 Features

- **User Authentication** – JWT login/logout with bcrypt password hashing
- **Drug Inventory** – CRUD operations via stored procedures; color-coded stock/expiry badges
- **Purchase Management** – Record supplier purchases; auto stock increment via trigger
- **Sales (POS)** – Live drug search, real-time total, invoice print; auto stock deduction via trigger
- **Sales History** – Full transaction log with date filter & search
- **Expiry Alerts** – Critical/Warning/Notice color-coded dashboard
- **Messaging** – Internal staff inbox/sent messaging via stored procedure
- **Daily Report** – Cursor-based sales report generated server-side

---

## 🗄️ Database Structure

```
pharmacy_db
├── USERS           (id, name, password, salary, phone, dob, gender, address, role)
├── LOGIN           (login_id, user_id, date, time, type)
├── COMPANY         (company_id, name, address, phone)
├── DRUGS           (barcode PK, name, type, dose, company_name FK, ...)
├── PURCHASE        (purchase_id, barcode FK, drug_name, quantity, cost_price, ...)
├── SALES           (sale_id, barcode FK, name, quantity, price, amount GENERATED, ...)
├── HISTORY_SALES   (history_id, name, barcode, time, date, amount, user_name, ...)
├── EXPIRY          (expiry_id, product_name, product_code FK, quantity_remaining, ...)
└── MESSAGE_HISTORY (message_id, message_from FK, message_to FK, message_text, ...)
```

**DBMS Concepts Demo:**

- ✅ Constraints: PRIMARY KEY, FOREIGN KEY, NOT NULL, UNIQUE, CHECK
- ✅ Views: `available_drugs_view`, `sales_summary_view`, `near_expiry_view`, `sales_history_view`, `purchase_history_view`
- ✅ Triggers: Stock deduction on sale, stock restore on delete, stock increment on purchase, auto history insert, expiry flagging
- ✅ Stored Procedures: `add_drug()`, `purchase_drug()`, `sell_medicine()`, `send_message()`, `generate_daily_sales_report()`
- ✅ Cursors: Used in `generate_daily_sales_report` procedure
- ✅ Transactions: COMMIT/ROLLBACK in all stored procedures
- ✅ Joins: INNER JOIN, LEFT JOIN, RIGHT JOIN demonstrated across views and controllers
- ✅ Normalization: 3NF

---

## 🚀 Step-by-Step Setup

### Step 1: Install Prerequisites

1. **MySQL Workbench** – Download from [https://dev.mysql.com/downloads/workbench/](https://dev.mysql.com/downloads/workbench/)
2. **Node.js v18+** – Download from [https://nodejs.org](https://nodejs.org)

### Step 2: Import Database (MySQL Workbench)

1. Open MySQL Workbench and connect to your local MySQL server
2. Open the **SQL Editor** (File → Open SQL Script)
3. Import in this exact order:

```
database/schema.sql      ← Creates pharmacy_db and all tables + seed data
database/views.sql       ← Creates all views
database/triggers.sql    ← Creates all triggers
database/procedures.sql  ← Creates all stored procedures + cursor report
```

For each file: Open → Execute All (⚡ button or Ctrl+Shift+Enter)

### Step 3: Configure Backend

Edit `backend/.env`:

```env
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=your_mysql_root_password   ← CHANGE THIS
DB_NAME=pharmacy_db
JWT_SECRET=pharmacy_jwt_secret_key_2024
PORT=5000
```

### Step 4: Install Node.js Dependencies

```powershell
cd backend
npm install
```

### Step 5: Start the Backend Server

```powershell
npm start
```

You should see:

```
🏥  Pharmacy Management System API
✅  Server running on http://localhost:5000
✅  MySQL connected to database: pharmacy_db
```

### Step 6: Open the Frontend

Open `frontend/login.html` directly in your browser, or:

```
http://localhost:5000/frontend/login.html
```

---

## 🔑 Default Credentials

| Role  | Phone      | Password |
| ----- | ---------- | -------- |
| Admin | 9999999999 | admin123 |

> **Note:** After importing `schema.sql`, you need to update the admin password hash.
> Run this in MySQL Workbench after importing:

```sql
USE pharmacy_db;
UPDATE USERS
SET password = '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi'
WHERE phone = '9999999999';
-- This sets the password to: admin123
```

---

## 📁 Project Structure

```
pharmacy-management-system/
├── backend/
│   ├── server.js            # Express app entry point
│   ├── db.js                # MySQL connection pool
│   ├── package.json
│   ├── .env                 # ← Configure your DB credentials here
│   ├── routes/
│   │   ├── auth.js
│   │   ├── drugs.js
│   │   ├── sales.js
│   │   ├── purchase.js
│   │   ├── expiry.js
│   │   ├── messages.js
│   │   ├── users.js
│   │   └── report.js
│   └── controllers/
│       ├── authController.js
│       ├── drugController.js
│       ├── salesController.js
│       ├── purchaseController.js
│       ├── expiryController.js
│       ├── messageController.js
│       ├── userController.js
│       └── reportController.js
├── frontend/
│   ├── login.html           # Login + Registration
│   ├── dashboard.html       # Home with stats & quick actions
│   ├── inventory.html       # Drug CRUD with search
│   ├── purchase.html        # Purchase recording
│   ├── sales.html           # POS with invoice
│   ├── history.html         # Sales history log
│   ├── expiry.html          # Expiry alerts
│   ├── messages.html        # Staff messaging
│   ├── css/
│   │   └── style.css        # Complete dark-theme stylesheet
│   └── js/
│       └── app.js           # Shared utilities & API wrapper
├── database/
│   ├── schema.sql           # Tables, constraints, seed data
│   ├── views.sql            # SQL views
│   ├── triggers.sql         # SQL triggers
│   └── procedures.sql       # Stored procedures + Cursor
└── README.md
```

---

## 🔌 API Endpoints

| Method | Endpoint                            | Description                        |
| ------ | ----------------------------------- | ---------------------------------- |
| POST   | `/api/auth/login`                   | Login (returns JWT)                |
| POST   | `/api/auth/register`                | Register new user                  |
| GET    | `/api/drugs`                        | List all drugs                     |
| POST   | `/api/drugs/addDrug`                | Add drug (stored procedure)        |
| PUT    | `/api/drugs/updateDrug`             | Update drug                        |
| DELETE | `/api/drugs/deleteDrug/:barcode`    | Delete drug                        |
| POST   | `/api/sales`                        | Sell medicine (stored procedure)   |
| GET    | `/api/sales`                        | Today's sales                      |
| GET    | `/api/sales/history`                | Full sales history                 |
| POST   | `/api/purchase`                     | Record purchase (stored procedure) |
| GET    | `/api/expiry`                       | Near-expiry medicines              |
| POST   | `/api/messages/sendMessage`         | Send message (stored procedure)    |
| GET    | `/api/messages?user_id=X`           | Get inbox/sent messages            |
| GET    | `/api/report/daily?date=YYYY-MM-DD` | Cursor-based daily report          |

---

## 🛠️ Troubleshooting

**Cannot connect to MySQL:**

- Check `DB_PASSWORD` in `.env` matches your MySQL root password
- Make sure MySQL service is running in MySQL Workbench

**`CALL add_drug` fails:**

- Ensure you imported `procedures.sql` after `schema.sql`
- Check that the company name exists in the `COMPANY` table

**CORS error in browser:**

- Make sure the Express server is running on port 5000
- The backend uses the `cors` package which allows all origins by default

---

## 📸 Pages

| Page             | Description                                       |
| ---------------- | ------------------------------------------------- |
| `login.html`     | Login + Register with glassmorphism UI            |
| `dashboard.html` | Stats, recent sales, expiry alerts, quick actions |
| `inventory.html` | Full drug list with search, add/edit/delete       |
| `purchase.html`  | Record drug purchases from suppliers              |
| `sales.html`     | POS-style sell page with invoice generator        |
| `history.html`   | Full sales history, filters & totals              |
| `expiry.html`    | Color-coded expiry alert dashboard                |
| `messages.html`  | Inbox/Sent internal messaging                     |
