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
└── docs/images/
    ├── erd_diagram.png, tbl_*.png  # ER diagram and table data
    ├── queries/                    # Output image of every query (q01 – q17)
    └── tests/                      # Output image of every constraint test (t01 – t14)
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

Every query and test case below is shown with its **SQL** and the **actual output** returned by MySQL 8.0 when run against the sample data.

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

#### Query 1 – View all customers

```sql
SELECT * FROM customers ORDER BY customer_id;
```

**Output:**

![Query 1 output](docs/images/queries/q01.png)

#### Query 2 – INNER JOIN: orders with customer details

```sql
SELECT o.order_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       o.order_date, o.order_status
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id
ORDER BY o.order_id;
```

**Output:**

![Query 2 output](docs/images/queries/q02.png)

#### Query 3 – LEFT JOIN: include customers who have not placed an order

```sql
SELECT c.customer_id, c.first_name, c.last_name, o.order_id
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
ORDER BY c.customer_id;
```

> **Note:** in the current sample data every customer has at least one order, so no row shows `NULL`. To see the `LEFT JOIN` effect, insert a customer without orders and run the query again.

**Output:**

![Query 3 output](docs/images/queries/q03.png)

#### Query 4 – Multi-table JOIN: order line details

```sql
SELECT o.order_id, p.product_name, oi.quantity, oi.unit_price,
       (oi.quantity * oi.unit_price) AS line_total
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
ORDER BY o.order_id, p.product_name;
```

**Output:**

![Query 4 output](docs/images/queries/q04.png)

#### Query 5 – GROUP BY: total sales value by order status

```sql
SELECT o.order_status,
       SUM(oi.quantity * oi.unit_price) AS total_order_value
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_status
ORDER BY total_order_value DESC;
```

**Output:**

![Query 5 output](docs/images/queries/q05.png)

#### Query 6 – HAVING: customers whose total order value is above 3000

```sql
SELECT c.customer_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       SUM(oi.quantity * oi.unit_price) AS lifetime_order_value
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING SUM(oi.quantity * oi.unit_price) > 3000;
```

**Output:**

![Query 6 output](docs/images/queries/q06.png)

#### Query 7 – Subquery: products priced above the average product price

```sql
SELECT product_name, unit_price
FROM products
WHERE unit_price > (SELECT AVG(unit_price) FROM products)
ORDER BY unit_price DESC;
```

**Output:**

![Query 7 output](docs/images/queries/q07.png)

#### Query 8 – IN operator: orders in selected statuses

```sql
SELECT order_id, customer_id, order_status
FROM orders
WHERE order_status IN ('Shipped', 'Delivered');
```

**Output:**

![Query 8 output](docs/images/queries/q08.png)

#### Query 9 – BETWEEN operator: products within a price range

```sql
SELECT product_name, unit_price
FROM products
WHERE unit_price BETWEEN 500 AND 2000
ORDER BY unit_price;
```

**Output:**

![Query 9 output](docs/images/queries/q09.png)

#### Query 10 – CASE: readable payment status

```sql
SELECT payment_id, order_id, amount,
       CASE
           WHEN payment_status = 'Paid' THEN 'Successful'
           WHEN payment_status = 'Refunded' THEN 'Refund completed'
           WHEN payment_status = 'Failed' THEN 'Unsuccessful'
           ELSE 'Action required'
       END AS payment_result
FROM payments;
```

**Output:**

![Query 10 output](docs/images/queries/q10.png)

#### Query 11 – Aggregate: product quantity sold

```sql
SELECT p.product_name, SUM(oi.quantity) AS total_quantity_sold
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_quantity_sold DESC;
```

**Output:**

![Query 11 output](docs/images/queries/q11.png)

#### Query 12 – View usage

```sql
SELECT * FROM vw_order_summary ORDER BY order_date DESC;
```

**Output:**

![Query 12 output](docs/images/queries/q12.png)

#### Query 13 – Find orders that have no payment record (expected: no rows in sample data)

```sql
SELECT o.order_id
FROM orders o
LEFT JOIN payments p ON p.order_id = o.order_id
WHERE p.payment_id IS NULL;
```

**Output** – 0 rows is the expected (healthy) result:

![Query 13 output](docs/images/queries/q13.png)

#### Query 14 – Data quality checks: duplicate emails (expected: no rows)

```sql
SELECT email, COUNT(*) AS duplicate_count
FROM customers
GROUP BY email
HAVING COUNT(*) > 1;
```

**Output** – 0 rows is the expected (healthy) result:

![Query 14 output](docs/images/queries/q14.png)

#### Query 15 – Data quality checks: invalid stock (expected: no rows; CHECK constraint also protects it)

```sql
SELECT product_id, product_name, stock_quantity
FROM products
WHERE stock_quantity < 0;
```

**Output** – 0 rows is the expected (healthy) result:

![Query 15 output](docs/images/queries/q15.png)

#### Query 16 – Monthly order count and order value

```sql
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
       COUNT(DISTINCT o.order_id) AS order_count,
       SUM(oi.quantity * oi.unit_price) AS order_value
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY order_month;
```

**Output:**

![Query 16 output](docs/images/queries/q16.png)

#### Query 17 – Transaction practice (safe demonstration; rolled back)

```sql
START TRANSACTION;
UPDATE products
SET stock_quantity = stock_quantity - 1
WHERE product_id = 1 AND stock_quantity >= 1;
SELECT product_id, product_name, stock_quantity
FROM products WHERE product_id = 1;
ROLLBACK;
-- Verify stock is restored after ROLLBACK.
SELECT product_id, product_name, stock_quantity
FROM products WHERE product_id = 1;
```

**Output:**

*Inside the transaction (after UPDATE)*

![Query 17 output](docs/images/queries/q17_a.png)

*After ROLLBACK (stock restored)*

![Query 17 output](docs/images/queries/q17_b.png)

### 2. Data-quality checks (Queries 13, 14, 15)

All three queries return **0 rows**, which is the expected (healthy) result:

| Check | Result |
|---|---|
| Orders without a payment record | ✅ 0 rows |
| Duplicate customer emails | ✅ 0 rows |
| Products with negative stock | ✅ 0 rows |

Extra consistency check: every payment amount equals the order total shown in `vw_order_summary` (e.g. order 1 = 2×850 + 650 = **2350.00**).

### 3. Constraint tests (`03_constraint_tests.sql`)

Each statement below is **expected to fail**. All 13 were rejected by MySQL with the error shown in the output image.

| Test | Rule being tested | Result | MySQL error |
|---|---|:---:|---|
| T1 | Duplicate customer email | ✅ Rejected | 1062 Duplicate entry |
| T2 | NULL first name | ✅ Rejected | 1048 Column cannot be null |
| T3 | Negative product price | ✅ Rejected | 3819 CHECK constraint violated |
| T4 | Negative stock | ✅ Rejected | 3819 CHECK constraint violated |
| T5 | Duplicate SKU | ✅ Rejected | 1062 Duplicate entry |
| T6 | Order for non-existent customer | ✅ Rejected | 1452 Foreign key fails |
| T7 | Product in non-existent category | ✅ Rejected | 1452 Foreign key fails |
| T8 | Order item quantity = 0 | ✅ Rejected | 3819 CHECK constraint violated |
| T9 | Same product twice in one order | ✅ Rejected | 1062 Duplicate entry |
| T10 | Payment amount = 0 | ✅ Rejected | 3819 CHECK constraint violated |
| T11 | Duplicate transaction reference | ✅ Rejected | 1062 Duplicate entry |
| T12 | Invalid order status value | ✅ Rejected | 1265 Data truncated (strict mode) |
| T13 | Delete customer who has orders | ✅ Rejected | 1451 Cannot delete parent row |
| T14 | `ON DELETE CASCADE` | ✅ Works | Deleting order 6 removed its 1 line item (1 → 0) |

#### T1 – UNIQUE: duplicate customer email

```sql
INSERT INTO customers (first_name, last_name, email) VALUES ('Test','User','ayesha.rahman@example.com');
```

**Output:**

![T1 output](docs/images/tests/t01.png)

#### T2 – NOT NULL: customer without first name

```sql
INSERT INTO customers (first_name, last_name, email) VALUES (NULL,'User','null.name@example.com');
```

**Output:**

![T2 output](docs/images/tests/t02.png)

#### T3 – CHECK: product with negative price

```sql
INSERT INTO products (category_id, product_name, sku, unit_price, stock_quantity) VALUES (1,'Bad Price','SKU-BAD-1',-5.00,10);
```

**Output:**

![T3 output](docs/images/tests/t03.png)

#### T4 – CHECK: product with negative stock

```sql
INSERT INTO products (category_id, product_name, sku, unit_price, stock_quantity) VALUES (1,'Bad Stock','SKU-BAD-2',50.00,-1);
```

**Output:**

![T4 output](docs/images/tests/t04.png)

#### T5 – UNIQUE: duplicate SKU

```sql
INSERT INTO products (category_id, product_name, sku, unit_price, stock_quantity) VALUES (1,'Dup SKU','ELEC-MOU-001',50.00,1);
```

**Output:**

![T5 output](docs/images/tests/t05.png)

#### T6 – FOREIGN KEY: order for a customer that does not exist

```sql
INSERT INTO orders (customer_id, shipping_city) VALUES (999,'Dhaka');
```

**Output:**

![T6 output](docs/images/tests/t06.png)

#### T7 – FOREIGN KEY: product in a category that does not exist

```sql
INSERT INTO products (category_id, product_name, sku, unit_price, stock_quantity) VALUES (99,'No Category','SKU-BAD-3',50.00,1);
```

**Output:**

![T7 output](docs/images/tests/t07.png)

#### T8 – CHECK: order item with quantity 0

```sql
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES (6,1,0,850.00);
```

**Output:**

![T8 output](docs/images/tests/t08.png)

#### T9 – UNIQUE (composite): same product twice in one order

```sql
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES (1,1,1,850.00);
```

**Output:**

![T9 output](docs/images/tests/t09.png)

#### T10 – CHECK: payment amount of 0

```sql
INSERT INTO payments (order_id, amount, payment_method, payment_status) VALUES (1,0,'Cash','Paid');
```

**Output:**

![T10 output](docs/images/tests/t10.png)

#### T11 – UNIQUE: duplicate transaction reference

```sql
INSERT INTO payments (order_id, amount, payment_method, payment_status, transaction_ref) VALUES (1,100,'Cash','Paid','TXN-2026-0001');
```

**Output:**

![T11 output](docs/images/tests/t11.png)

#### T12 – ENUM: invalid order status

```sql
INSERT INTO orders (customer_id, order_status, shipping_city) VALUES (1,'Unknown','Dhaka');
```

**Output:**

![T12 output](docs/images/tests/t12.png)

#### T13 – FOREIGN KEY (RESTRICT): delete a customer who already has orders

```sql
DELETE FROM customers WHERE customer_id = 1;
```

**Output:**

![T13 output](docs/images/tests/t13.png)

#### T14 – ON DELETE CASCADE (this one SHOULD succeed): deleting an order removes its items

```sql
START TRANSACTION;
SELECT COUNT(*) AS items_before FROM order_items WHERE order_id = 6;
DELETE FROM payments WHERE order_id = 6;
DELETE FROM orders   WHERE order_id = 6;
SELECT COUNT(*) AS items_after  FROM order_items WHERE order_id = 6;
ROLLBACK;
SELECT (SELECT COUNT(*) FROM orders) AS orders_count, (SELECT COUNT(*) FROM order_items) AS items_count;
```

**Output:**

*Before deleting order 6*

![T14 output](docs/images/tests/t14_a.png)

*After deleting order 6 (cascade removed its line item)*

![T14 output](docs/images/tests/t14_b.png)

*After ROLLBACK (data restored)*

![T14 output](docs/images/tests/t14_c.png)

### 4. Transaction test (Query 17)

Stock of *Wireless Mouse* is reduced inside a transaction and then rolled back (output images are under **Query 17** above):

| Step | stock_quantity |
|---|---:|
| Before | 45 |
| Inside transaction (after `UPDATE`) | 44 |
| After `ROLLBACK` | **45** ✅ |

The same rollback is used at the end of `03_constraint_tests.sql`: the row counts stay at **6 orders / 10 order items** (see image **T14 – After ROLLBACK**), proving the test data never pollutes the database.

---


## 🧠 Key takeaways
- Business rules (positive prices, non-negative stock, valid statuses) are enforced **inside the database**, not only in the application.
- Foreign keys protect order history: customers and products that are in use cannot be deleted.
- Sample data is consistent: payments match order totals, so the data-quality checks return clean results.
- Transactions let you test changes safely and undo them with `ROLLBACK`.

## 👤 Author
**Meem Mahmuda** · [LinkedIn](https://www.linkedin.com/in/mahmuda-binte-sayeed/) · [GitHub](https://github.com/meemmahmuda)
