# Retail Sales & Business Performance Analysis — MySQL

A portfolio project that uses MySQL to analyse a fictional multi-city retail business across sales, customers, products, payments and returns. The project includes a relational database, CSV data loading scripts, 38 business-focused SQL analyses, reusable views, a stored procedure and data-quality checks.

> **Dataset note:** All records are synthetic and contain no real customer information. The project is intended to demonstrate database and analytics skills, not to represent the performance of an actual retailer.

## Project at a glance

| Item | Details |
|---|---|
| Database | `retail_analytics` |
| SQL platform | MySQL 8.0+ / MySQL Workbench |
| Data coverage | 2023–2025 |
| Customers | 1,500 |
| Products | 100 |
| Categories | 8 |
| Orders | 6,500 |
| Order line items | 14,091 |
| Payment records | 6,500 |
| Return records | 246 |
| Analysis | 38 numbered SQL queries |

## Business objectives

- Measure order volume, revenue, average order value and cancellations.
- Analyse revenue trends by month, year, state and city.
- Identify high-performing products, categories and brands.
- Estimate product-level gross profit and category gross margin.
- Understand customer segments, lifetime value, repeat purchasing and acquisition cohorts.
- Review payment-method mix, payment failures, returns and refund reasons.
- Explore basket size, product-pair affinity and category revenue contribution.
- Validate referential integrity and selected business rules.

## Database structure

The database contains seven related tables:

| Table | Purpose | Relationship |
|---|---|---|
| `categories` | Product category lookup | One category has many products |
| `customers` | Customer profile and signup details | One customer has many orders |
| `products` | Product, brand, price and unit-cost details | One product can appear in many order items |
| `orders` | Order date, status and order-level totals | One order has many order items |
| `order_items` | Products, quantities, discounts and line totals per order | Links orders and products |
| `payments` | Payment method, status and amount | One payment record per order |
| `returns` | Return date, reason and refund amount | Zero or one return record per order |

Relationship overview:

```text
categories ──< products ──< order_items >── orders >── customers
                                      orders ── payments
                                      orders ── returns
```

See [`docs/data_dictionary.md`](docs/data_dictionary.md) for key columns and grain definitions.

## SQL techniques demonstrated

- Filtering, sorting, aliases and calculated columns
- Aggregate functions: `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`
- Multi-table `INNER JOIN` and `LEFT JOIN`
- Conditional aggregation and `CASE`
- Subqueries and common table expressions (CTEs)
- Window functions: `ROW_NUMBER`, `DENSE_RANK`, `LAG`, and cumulative `SUM() OVER()`
- Date functions and period-based analysis
- Views: `vw_monthly_sales` and `vw_product_profitability`
- Stored procedure: `sp_sales_summary`
- Data-quality checks using joins and `UNION ALL`

## Business questions covered

The SQL analysis script contains 38 numbered queries, grouped below:

1. Overall business KPIs
2. Monthly revenue trend
3. Year-over-year revenue growth
4. Revenue by state
5. Revenue by city
6. Top 10 products by revenue
7. Category performance
8. Estimated gross profit by product
9. Gross margin by category
10. Customer segment performance
11. Top customers by lifetime value
12. Repeat customer rate
13. First-time versus returning customer revenue
14. Average days between customer orders
15. Payment-method mix
16. Monthly cancellation rate
17. Return rate by product category
18. Return reasons and refunds
19. Discount impact on units and line revenue
20. Product ranking within each category
21. Top 3 products per category
22. Cumulative monthly revenue
23. Month-over-month revenue change
24. Customers with no orders
25. Customers without a purchase within 30 days of signup
26. Order basket size
27. Frequently purchased product pairs
28. Category revenue contribution (Pareto-style)
29. Revenue and estimated gross profit by brand
30. Monthly new-customer acquisition
31. Customer signup and first-purchase cohorts
32. Payment failure rate by method
33. Orders above average order value
34. Create reusable monthly sales view
35. Query the monthly sales view
36. Create reusable product profitability view
37. Create date-range sales-summary stored procedure
38. Data-quality checks for orphan and invalid records

The complete SQL is in [`sql/03_business_analysis.sql`](sql/03_business_analysis.sql). A readable question list is also available in [`docs/business_questions.md`](docs/business_questions.md).

## Selected execution screenshots

The screenshots below are from MySQL Workbench and show selected query results and database objects from the project.

### Overall business KPIs

![Overall business KPIs](screenshots/01-overall-business-kpis.png)

### Monthly revenue trend

![Monthly revenue trend](screenshots/02-monthly-revenue-trend.png)

### First-time versus returning customer revenue

![First-time versus returning customer revenue](screenshots/03-first-time-vs-returning-revenue.png)

### Frequently purchased product pairs

![Frequently purchased product pairs](screenshots/04-frequently-purchased-product-pairs.png)

### Payment failure rate by method

![Payment failure rate by method](screenshots/05-payment-failure-by-method.png)

### Reusable monthly sales view

![Monthly sales view](screenshots/06-monthly-sales-view.png)

### Data-quality validation

![Data quality validation](screenshots/07-data-quality-validation.png)

## Key results and validation

The overall KPI query returned:

- **6,500** total orders
- **1,483** customers with orders
- **3,368,848.61** gross order value from non-cancelled orders
- **543.28** average order value
- **299** cancelled orders

The final data-quality query returned zero issues in each of its four checks: orders without a matching customer, order items without a matching order, negative order totals and non-positive quantities.

## Setup in MySQL Workbench

1. Download or clone this repository.
2. Open `sql/01_schema.sql` in MySQL Workbench and execute it to create the database and tables.
3. Keep the `data/` and `sql/` folders together. Open `sql/02_load_data.sql`.
4. In the `LOAD DATA LOCAL INFILE` statements, update the CSV paths to the correct local paths if Workbench does not resolve the relative paths.
5. If local file loading is disabled, enable `local_infile` for your trusted local MySQL setup and reconnect.
6. Execute the data-loading script and review its validation counts.
7. Open `sql/03_business_analysis.sql` and execute the numbered queries. Run the stored procedure definition as a complete block, including its `DELIMITER` statements.

To test the stored procedure after creating it, run:

```sql
CALL sp_sales_summary('2025-01-01', '2025-12-31');
```

Alternatively, after running `01_schema.sql`, use MySQL Workbench's **Table Data Import Wizard** to import the CSVs into their matching tables. Import parent tables before dependent tables: categories, customers and products, followed by orders, order_items, payments and returns.

## Metric definitions and limitations

- **Gross order value / revenue:** Sum of `orders.order_total` for orders whose status is not `Cancelled`; this includes shipping and tax.
- **Product revenue:** Sum of `order_items.line_total`; this excludes order-level shipping and tax.
- **Estimated gross profit:** Product line revenue less quantity multiplied by product unit cost. This is an estimate, not audited accounting profit, and excludes operating costs, shipping, tax and other overhead.
- **Average order value:** Average `order_total` for non-cancelled orders.
- **Repeat customer:** A customer with more than one non-cancelled order.
- **Return rate:** The category return-rate query compares returned orders with delivered orders. Because returns are recorded at order level, one returned order can be attributed to multiple categories when its basket contains products from multiple categories.
- The dataset is synthetic. Findings should be described as analytical examples, not claims about a real company.

## Repository structure

```text
mysql-retail-analytics/
├── data/
│   ├── categories.csv
│   ├── customers.csv
│   ├── products.csv
│   ├── orders.csv
│   ├── order_items.csv
│   ├── payments.csv
│   └── returns.csv
├── docs/
│   ├── business_questions.md
│   └── data_dictionary.md
├── screenshots/
│   ├── 01-overall-business-kpis.png
│   ├── 02-monthly-revenue-trend.png
│   ├── 03-first-time-vs-returning-revenue.png
│   ├── 04-frequently-purchased-product-pairs.png
│   ├── 05-payment-failure-by-method.png
│   ├── 06-monthly-sales-view.png
│   └── 07-data-quality-validation.png
├── sql/
│   ├── 01_schema.sql
│   ├── 02_load_data.sql
│   └── 03_business_analysis.sql
└── README.md
```

## Tools

- MySQL 8.0+
- MySQL Workbench
- SQL

---

**Suggested repository description:** MySQL retail analytics project with relational database design, 6,500 synthetic orders, 38 business-focused SQL queries, customer and product analysis, window functions, views, a stored procedure and data-quality checks.
