# 🛒 E-Commerce Database Testing Project (MySQL)

A relational **E-Commerce database** designed in MySQL 8 together with an **automated SQL test suite** that validates constraints, data integrity, business logic (triggers & stored procedures) and query performance.

> **Result: 37 / 37 tests passing (100%)** · 7 tables · 3 views · 2 triggers · 1 stored procedure

---

## 🎯 What this project demonstrates

| Skill | Where |
|---|---|
| Database design & normalization (3NF) | `sql/01_schema.sql` |
| Constraints: PK, FK, UNIQUE, NOT NULL, CHECK, ENUM | `sql/01_schema.sql` |
| Triggers, stored procedures, views | `sql/03_programmability.sql` |
| Constraint (negative) testing | `tests/01_constraint_tests.sql` |
| Data integrity / data-quality testing | `tests/02_data_integrity_tests.sql` |
| Business-logic testing with transaction rollback | `tests/03_business_logic_tests.sql` |
| Reusable SQL test framework (assert procedures) | `tests/00_test_framework.sql` |
| Performance testing with `EXPLAIN` / `EXPLAIN ANALYZE` | `tests/05_performance_tests.sql` |

---

## 🗂️ ER Diagram

```mermaid
erDiagram
    CUSTOMERS  ||--o{ ORDERS      : places
    ORDERS     ||--|{ ORDER_ITEMS : contains
    PRODUCTS   ||--o{ ORDER_ITEMS : "appears in"
    CATEGORIES ||--o{ PRODUCTS    : classifies
    CATEGORIES ||--o{ CATEGORIES  : "parent of"
    ORDERS     ||--o{ PAYMENTS    : "paid by"
    PRODUCTS   ||--o{ STOCK_LOG   : audits

    CUSTOMERS   { int customer_id PK string email UK string status }
    CATEGORIES  { int category_id PK int parent_id FK string name UK }
    PRODUCTS    { int product_id PK int category_id FK string sku UK decimal price int stock_qty }
    ORDERS      { int order_id PK int customer_id FK string status decimal total_amount }
    ORDER_ITEMS { int order_item_id PK int order_id FK int product_id FK int quantity decimal unit_price }
    PAYMENTS    { int payment_id PK int order_id FK decimal amount string method }
    STOCK_LOG   { int log_id PK int product_id FK int change_qty string reason }
```

---

## 📁 Project Structure

```
ecommerce-db-testing/
├── README.md
├── sql/
│   ├── 01_schema.sql             # Tables, constraints, indexes
│   ├── 02_seed_data.sql          # Sample data (10 customers, 12 products, 10 orders ...)
│   ├── 03_programmability.sql    # Views, triggers, stored procedure
│   └── run_all.sql               # Runs everything in order (CLI)
└── tests/
    ├── 00_test_framework.sql     # test_results table + assert procedures
    ├── 01_constraint_tests.sql   # 14 tests
    ├── 02_data_integrity_tests.sql # 10 tests
    ├── 03_business_logic_tests.sql # 13 tests
    ├── 04_test_report.sql        # Pass/fail summary report
    └── 05_performance_tests.sql  # Index impact on 100k rows
```

---

## ▶️ How to run

**Requirements:** MySQL 8.0.18+ (for `CHECK` constraints and `EXPLAIN ANALYZE`) and MySQL Workbench.

### Option A: MySQL Workbench
Open each file via **File → Open SQL Script** and execute it (⚡ button) **in this order**:

`01_schema` → `02_seed_data` → `03_programmability` → `00_test_framework` → `01_constraint_tests` → `02_data_integrity_tests` → `03_business_logic_tests` → `04_test_report`

(`05_performance_tests` is optional and independent.)

### Option B: Command line
```bash
mysql -u root -p < sql/run_all.sql
```

---

## 🧪 Test Framework

A small framework built with stored procedures. Each test records its result in `test_results`:

| Procedure | Passes when |
|---|---|
| `sp_assert_error(id, category, description, sql)` | the SQL **fails** (negative test) |
| `sp_assert_success(id, category, description, sql)` | the SQL **succeeds** (positive test) |
| `sp_assert_equals(id, category, description, expected, query)` | the query returns exactly `expected` |

Test data is created inside a transaction and **rolled back**, so the database is never polluted.

```sql
CALL sp_assert_error('TC-C01','Constraint',
  'Duplicate customer email is rejected (UNIQUE)',
  "INSERT INTO customers(first_name,last_name,email) VALUES ('Test','User','rahim.uddin@example.com')");
```

### Test Case Catalog

| Group | IDs | What is verified |
|---|---|---|
| **Constraint** | TC-C01 – C14 | UNIQUE, NOT NULL, CHECK, FK, RESTRICT delete, ENUM validation, valid insert |
| **Data Integrity** | TC-I01 – I10 | No orphan rows, totals match line items, no negative stock, payments match orders, row counts |
| **Business Logic** | TC-B01 – B13 | Stock deduction trigger, auto order total, audit log, insufficient-stock & inactive-product blocking, `sp_cancel_order`, views |

### Sample report output

```
+-------------+--------+--------+-----------+
| total_tests | passed | failed | pass_rate |
+-------------+--------+--------+-----------+
|          37 |     37 |      0 | 100.0%    |
+-------------+--------+--------+-----------+
```

---

## ⚡ Performance Test Result

`tests/05_performance_tests.sql` generates 100,000 rows and compares the same query before/after adding an index.

| | Access type | Rows examined | Actual time |
|---|---|---|---|
| Before index | `ALL` (full table scan) | 100,000 | ~22 ms |
| After index  | `ref` (index lookup)    | 81      | ~0.4 ms |

---

## 🧠 Key Design Decisions
- **`CHECK` constraints** enforce business rules at the database level (price > 0, stock ≥ 0, valid email).
- **Triggers** keep stock, order total and audit log consistent automatically.
- **`ON DELETE RESTRICT`** protects financial history; **`CASCADE`** is used only for order → order_items.
- **Self-referencing `categories`** supports category hierarchy (e.g. Electronics → Smartphones).
- **Strict SQL mode** is assumed (default in MySQL 8) so invalid ENUM values are rejected.

---

## 👤 Author
**Your Name** · [LinkedIn](https://linkedin.com/in/your-profile) · [GitHub](https://github.com/your-username)
