# E-Commerce SQL Data Analytics Project

An end-to-end relational database and business analytics project built entirely in **MySQL 8.0+**. This project models a 7-table e-commerce system (`ecommerce_analytics`) and answers core business questions across sales, customers, products, profitability, cohort retention, and returns.

## Tech Stack
- **Database:** MySQL 8.0+
- **IDE:** MySQL Workbench
- **Key SQL Concepts:** Joins, Aggregations, Subqueries, CTEs, Recursive CTEs, Window Functions (`LAG`, `LEAD`, `RANK`, `DENSE_RANK`, `ROW_NUMBER`, Running Totals, Moving Averages), Views, Indexing, and `EXPLAIN`.

## Database Schema
The database consists of 7 normalized tables connected via Primary and Foreign Keys:
- `customers` | `orders` | `order_items` | `products` | `categories` | `payments` | `returns`

*(Add your exported `er_diagram.png` here using `![ER Diagram](er_diagram.png)`)*

## Analytical Modules
1. **Sales Analysis:** Monthly revenue, MoM growth %, running totals, and 3-month moving averages.
2. **Customer Analysis:** New vs. repeat buyers, VIP segmentation, and Customer Lifetime Value (CLV).
3. **Product Analysis:** Category-wise and overall product revenue rankings.
4. **Revenue & Profitability:** Gross revenue, net profit, profit margin %, and Average Order Value (AOV).
5. **Retention Analysis:** Customer cohort tracking and average days between repeat purchases.
6. **Returns Analysis:** Product-level return rates and return reason tracking.

## How to Run
1. Run `01_schema.sql` to create the `ecommerce_analytics` database and tables.
2. Run `02_sample_data.sql` to populate the tables with sample business records.
3. Run `03_analysis_queries.sql` to execute all 6 analytical modules.
4. Run `04_views_and_optimization.sql` to build reporting views and test index performance with `EXPLAIN`.