# Retail Order Management Database

A beginner-to-intermediate MySQL portfolio project designed to demonstrate relational database design, SQL querying, data integrity, and database testing skills.

## Project overview

This project models a small retail business. It stores customer information, product categories, products, customer orders, order line items, and payment records.

## Database design

The database contains six normalized tables:

| Table | Purpose |
|---|---|
| `customers` | Customer profile and contact information |
| `categories` | Product category master data |
| `products` | Product details, prices, and stock |
| `orders` | Customer order header and status |
| `order_items` | Products and quantities within each order |
| `payments` | Payment amount, method, status, and transaction reference |

### Relationships

- One customer can place many orders (1-to-many).
- One category can contain many products (1-to-many).
- One order can contain many order items (1-to-many).
- One product can appear in many order items (1-to-many).
- One order can have multiple payment records (1-to-many).

The `order_items` table connects orders and products and stores the purchase-time unit price.

## Features demonstrated

- Database and table creation
- Primary keys and foreign keys
- NOT NULL, UNIQUE, DEFAULT, ENUM, and CHECK constraints
- One-to-many relationships
- INNER JOIN, LEFT JOIN, and multi-table JOIN
- WHERE, IN, BETWEEN, ORDER BY
- GROUP BY, HAVING, aggregate functions
- Subqueries and CASE expressions
- Views
- Indexes
- Transactions with COMMIT/ROLLBACK practice
- Data integrity and negative test scenarios

## Tools and requirements

- MySQL Server 8.0.16 or later
- MySQL Workbench 8.x

## How to run in MySQL Workbench

1. Download or clone this repository.
2. Open MySQL Workbench and connect to your local MySQL Server.
3. Open `01_schema_and_seed.sql`.
4. Execute the complete script (lightning icon). It creates the database, tables, constraints, indexes, sample records, and a view.
5. Open `02_sql_queries.sql` and execute queries individually or section by section.
6. Review `03_database_test_scenarios.md` and execute the negative-test examples one at a time.

> The setup script drops and recreates the project tables so it can be rerun cleanly. Do not run it against a database containing data you need to keep.

## Suggested GitHub repository name

`mysql-retail-order-management-database`

## Suggested GitHub description

A MySQL portfolio project demonstrating relational database design, SQL queries, constraints, joins, views, indexes, transactions, and database testing scenarios.

## Screenshots to add

Create a `screenshots/` folder and add your own screenshots from MySQL Workbench:
- `01_schema_diagram.png` — EER diagram showing table relationships
- `02_table_data.png` — sample records in key tables
- `03_join_query.png` — multi-table JOIN result
- `04_order_summary_view.png` — view result
- `05_test_validation.png` — an example of a rejected invalid insert

Use screenshots from your own execution so recruiters can see that you ran and verified the project.

## Important portfolio note

This is a practice portfolio database with fictional sample data. Explain the design and testing scenarios honestly in an interview. Do not claim production deployment or real customer data.
