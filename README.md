# 🛍️ Retail Order Management Database (MySQL)

A relational database for a small retail business, built and tested in **MySQL 8.0 / MySQL Workbench**. It stores customers, products, orders, order items and payments, and is verified with **17 SQL analysis queries**, **data-quality checks**, **13 constraint (negative) tests** and a **transaction rollback demo**.

---

## 📌 Project at a glance

| | |
|---|---|
| **Database** | `retail_order_management` |
| **DBMS** | MySQL 8.0+ (needs 8.0.16+ for `CHECK` constraints) |
| **Objects** | 6 tables · 1 view · 5 secondary indexes |
| **Sample data** | 5 customers · 3 categories · 7 products · 6 orders · 10 order items · 6 payments |
| **Tested with** | Joins, aggregation, subqueries, `CASE`, data-quality checks, constraint tests, transactions |

---

## 🗺️ Entity Relationship Diagram

![ER Diagram](docs/images/erd_diagram.png)

**PK** = Primary Key · **FK** = Foreign Key · **UQ** = Unique · **CHK** = `CHECK` constraint · **ENUM** = restricted list of values

| Relationship | Type | Meaning |
|---|---|---|
| customers → orders | 1 : N | A customer can place many orders |
| orders → order_items | 1 : N | An order contains one or more line items |
| products → order_items | 1 : N | A product can appear in many orders |
| categories → products | 1 : N | A category groups many products |
| orders → payments | 1 : N | An order is paid by a payment record |

---

## 🗄️ Tables and Sample Data

### customers
![customers](docs/images/tbl_customers.png)

### categories
![categories](docs/images/tbl_categories.png)

### products
![products](docs/images/tbl_products.png)

### orders
![orders](docs/images/tbl_orders.png)

### order_items
![order_items](docs/images/tbl_order_items.png)

### payments
![payments](docs/images/tbl_payments.png)

### View: `vw_order_summary`
One row per order with the customer name and the calculated order total.

![vw_order_summary](docs/images/view_order_summary.png)

---

## 🛡️ Data Integrity Rules built into the schema

| Rule | How it is enforced |
|---|---|
| No duplicate customer email, SKU or transaction reference | `UNIQUE` |
| Required fields must not be empty | `NOT NULL` |
| Price, payment amount and quantity must be greater than 0 | `CHECK` |
| Stock can never be negative | `CHECK (stock_quantity >= 0)` |
| Order status / payment method / payment status only allow fixed values | `ENUM` |
| Same product cannot appear twice in one order | `UNIQUE (order_id, product_id)` |
| A customer / product / category referenced by other rows cannot be deleted | `FOREIGN KEY` (default `RESTRICT`) |
| Deleting an order also deletes its line items | `ON DELETE CASCADE` on `order_items` |
| Fast joins and filters | 5 indexes on customer+date, status, category, product, payment status |

---

## 📁 Repository Structure

```
retail-order-db/
├── README.md
├── sql/
│   ├── 01_schema_and_seed.sql      # Creates DB, tables, indexes, sample data, view
│   ├── 02_queries.sql              # 17 analysis & validation queries
│   └── 03_constraint_tests.sql     # 13 negative tests + cascade + rollback check
└── docs/images/                    # ER diagram and table screenshots
```

## ▶️ How to run (MySQL Workbench)

1. Open `sql/01_schema_and_seed.sql` → click ⚡ **Execute**. (Safe to re-run; it drops and recreates the tables.)
2. Open `sql/02_queries.sql` → run all, or run one query at a time with `Ctrl + Enter`.
3. Open `sql/03_constraint_tests.sql` → run **statement by statement** and watch the error in the *Output* panel.

Or from the command line:
```bash
mysql -u root -p < sql/01_schema_and_seed.sql
mysql -u root -p -t < sql/02_queries.sql
```

---

## 🔍 What was tested

### 1. SQL queries (`02_queries.sql`)

| # | Technique | Business question |
|---|---|---|
| 1 | `SELECT` | List all customers |
| 2 | `INNER JOIN` | Orders with customer details |
| 3 | `LEFT JOIN` | Customers including those without orders |
| 4 | Multi-table `JOIN` | Order line details with product names and line totals |
| 5 | `GROUP BY` | Sales value by order status |
| 6 | `HAVING` | Customers with total order value above 3000 |
| 7 | Subquery | Products priced above the average price |
| 8 | `IN` | Orders that are Shipped or Delivered |
| 9 | `BETWEEN` | Products priced 500 – 2000 |
| 10 | `CASE` | Convert payment status to readable text |
| 11 | Aggregate | Total quantity sold per product |
| 12 | View | Query `vw_order_summary` |
| 13 | Data quality | Orders without a payment record |
| 14 | Data quality | Duplicate customer emails |
| 15 | Data quality | Products with invalid (negative) stock |
| 16 | Date function | Monthly order count and value |
| 17 | Transaction | `UPDATE` stock, then `ROLLBACK` |

### Selected results

**#5 – Sales value by order status**

| order_status | total_order_value |
|---|---:|
| Delivered | 4560.00 |
| Shipped | 4450.00 |
| Processing | 2750.00 |
| Pending | 2500.00 |
| Cancelled | 850.00 |

**#6 – Customers with order value above 3000**

| customer_name | lifetime_order_value |
|---|---:|
| Ayesha Rahman | 5100.00 |
| Tanvir Hasan | 4450.00 |

**#7 – Products above the average price (average = 1290.00)**

| product_name | unit_price |
|---|---:|
| Mechanical Keyboard | 3200.00 |
| Electric Kettle | 1850.00 |

**#11 – Quantity sold per product**

| product_name | total_quantity_sold |
|---|---:|
| Wireless Mouse | 3 |
| USB-C Charger | 3 |
| SQL for Beginners | 2 |
| Water Bottle | 2 |
| Software Testing Fundamentals | 2 |
| Mechanical Keyboard | 1 |
| Electric Kettle | 1 |

**#16 – Monthly orders**

| order_month | order_count | order_value |
|---|---:|---:|
| 2026-01 | 2 | 6800.00 |
| 2026-02 | 3 | 5810.00 |
| 2026-03 | 1 | 2500.00 |

> **Note on #3:** in the current sample data every customer has at least one order, so no row shows `NULL`. To see the `LEFT JOIN` effect, insert a customer without orders and run the query again.

### 2. Data-quality checks (#13, #14, #15)

All three queries return **0 rows**, which is the expected (healthy) result:

| Check | Result |
|---|---|
| Orders without a payment record | ✅ 0 rows |
| Duplicate customer emails | ✅ 0 rows |
| Products with negative stock | ✅ 0 rows |

Extra consistency check: every payment amount equals the order total shown in `vw_order_summary` (e.g. order 1 = 2×850 + 650 = **2350.00**).

### 3. Constraint tests (`03_constraint_tests.sql`)

Each statement below is **expected to fail**. All 13 were rejected by MySQL with the error shown.

| Test | Rule being tested | Result | MySQL error |
|---|---|:---:|---|
| T1 | Duplicate customer email | ✅ Rejected | 1062 Duplicate entry |
| T2 | NULL first name | ✅ Rejected | 1048 Column cannot be null |
| T3 | Negative product price | ✅ Rejected | 3819 `chk_product_price` violated |
| T4 | Negative stock | ✅ Rejected | 3819 `chk_product_stock` violated |
| T5 | Duplicate SKU | ✅ Rejected | 1062 Duplicate entry |
| T6 | Order for non-existent customer | ✅ Rejected | 1452 Foreign key fails |
| T7 | Product in non-existent category | ✅ Rejected | 1452 Foreign key fails |
| T8 | Order item quantity = 0 | ✅ Rejected | 3819 `chk_item_quantity` violated |
| T9 | Same product twice in one order | ✅ Rejected | 1062 Duplicate entry `1-1` |
| T10 | Payment amount = 0 | ✅ Rejected | 3819 `chk_payment_amount` violated |
| T11 | Duplicate transaction reference | ✅ Rejected | 1062 Duplicate entry |
| T12 | Invalid order status value | ✅ Rejected | 1265 Data truncated (strict mode) |
| T13 | Delete customer who has orders | ✅ Rejected | 1451 Cannot delete parent row |
| T14 | `ON DELETE CASCADE` | ✅ Works | Deleting order 6 removed its 1 line item (1 → 0) |

### 4. Transaction test (#17)

Stock of *Wireless Mouse* is reduced inside a transaction and then rolled back:

| Step | stock_quantity |
|---|---:|
| Before | 45 |
| Inside transaction (after `UPDATE`) | 44 |
| After `ROLLBACK` | **45** ✅ |

The same rollback is used at the end of `03_constraint_tests.sql`: the row counts stay at **6 orders / 10 order items**, proving the test data never pollutes the database.

---

## 🧠 Key takeaways
- Business rules (positive prices, non-negative stock, valid statuses) are enforced **inside the database**, not only in the application.
- Foreign keys protect order history: customers and products that are in use cannot be deleted.
- Sample data is consistent: payments match order totals, so the data-quality checks return clean results.
- Transactions let you test changes safely and undo them with `ROLLBACK`.

## 👤 Author
**Meem Mahmuda** · [LinkedIn](https://www.linkedin.com/in/mahmuda-binte-sayeed/) · [GitHub](https://github.com/meemmahmuda)
