# Database Testing Scenarios

Run these checks against `retail_order_management` after importing the schema and sample data.
For negative tests, execute one statement at a time and confirm MySQL rejects invalid data.

| ID | Area | Test scenario | Expected result |
|---|---|---|---|
| DB-001 | Customer | Insert a customer with all required fields and a unique email | Insert succeeds |
| DB-002 | Customer | Insert another customer using `ayesha.rahman@example.com` | Rejected by UNIQUE constraint |
| DB-003 | Customer | Insert a customer with email set to NULL | Rejected because email is NOT NULL |
| DB-004 | Category | Insert a duplicate category name `Electronics` | Rejected by UNIQUE constraint |
| DB-005 | Product | Insert a product with unit_price = 0 | Rejected by CHECK constraint |
| DB-006 | Product | Insert a product with stock_quantity = -5 | Rejected by CHECK constraint |
| DB-007 | Product | Insert a product with a non-existing category_id | Rejected by foreign key |
| DB-008 | Order | Insert an order with a non-existing customer_id | Rejected by foreign key |
| DB-009 | Order item | Insert an order item with quantity = 0 | Rejected by CHECK constraint |
| DB-010 | Order item | Insert the same product twice for the same order | Rejected by composite UNIQUE constraint |
| DB-011 | Payment | Insert a payment with a non-existing order_id | Rejected by foreign key |
| DB-012 | Payment | Insert a payment with amount = -100 | Rejected by CHECK constraint |
| DB-013 | Referential integrity | Delete a product referenced by order_items | Rejected by foreign key |
| DB-014 | View | Query `vw_order_summary` | One summary row per order that has items |
| DB-015 | JOIN | Run customer LEFT JOIN orders | Customers without orders would still appear |
| DB-016 | Transaction | Update stock inside a transaction and ROLLBACK | Original stock value is restored |

## Example negative-test SQL

```sql
USE retail_order_management;

-- DB-002: duplicate email; expect a duplicate-key error.
INSERT INTO customers (first_name, last_name, email)
VALUES ('Test', 'Duplicate', 'ayesha.rahman@example.com');

-- DB-005: zero price; expect a CHECK constraint error.
INSERT INTO products (category_id, product_name, sku, unit_price, stock_quantity)
VALUES (1, 'Invalid Product', 'TEST-INVALID-001', 0, 10);

-- DB-007: invalid category reference; expect a foreign-key error.
INSERT INTO products (category_id, product_name, sku, unit_price, stock_quantity)
VALUES (999, 'Invalid Category Product', 'TEST-INVALID-002', 100, 10);
```

**Note:** MySQL versions before 8.0.16 may parse but not enforce CHECK constraints. Use MySQL 8.0.16+ for the expected CHECK-constraint results.
