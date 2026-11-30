USE retail_analytics;

-- 01. Overall business KPIs
SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS unique_customers,
    ROUND(SUM(CASE WHEN o.order_status <> 'Cancelled' THEN o.order_total ELSE 0 END),2) AS gross_order_value,
    ROUND(AVG(CASE WHEN o.order_status <> 'Cancelled' THEN o.order_total END),2) AS avg_order_value,
    SUM(CASE WHEN o.order_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders
FROM orders o;

-- 02. Monthly revenue trend (exclude cancelled orders)
SELECT DATE_FORMAT(order_date,'%Y-%m') AS sales_month,
       ROUND(SUM(order_total),2) AS revenue,
       COUNT(*) AS orders
FROM orders
WHERE order_status <> 'Cancelled'
GROUP BY DATE_FORMAT(order_date,'%Y-%m')
ORDER BY sales_month;

-- 03. Year-over-year revenue
WITH yearly AS (
    SELECT YEAR(order_date) AS sales_year, SUM(order_total) AS revenue
    FROM orders WHERE order_status <> 'Cancelled'
    GROUP BY YEAR(order_date)
)
SELECT sales_year, ROUND(revenue,2) AS revenue,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY sales_year)) /
       NULLIF(LAG(revenue) OVER (ORDER BY sales_year),0) * 100,2) AS yoy_growth_pct
FROM yearly;

-- 04. Revenue by state
SELECT c.state, ROUND(SUM(o.order_total),2) AS revenue
FROM orders o JOIN customers c ON o.customer_id=c.customer_id
WHERE o.order_status <> 'Cancelled'
GROUP BY c.state ORDER BY revenue DESC;

-- 05. Revenue by city
SELECT c.city, COUNT(o.order_id) AS orders, ROUND(SUM(o.order_total),2) AS revenue
FROM orders o JOIN customers c ON o.customer_id=c.customer_id
WHERE o.order_status <> 'Cancelled'
GROUP BY c.city ORDER BY revenue DESC;

-- 06. Top 10 products by revenue
SELECT p.product_id,p.product_name, SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.line_total),2) AS product_revenue
FROM order_items oi JOIN products p ON oi.product_id=p.product_id
JOIN orders o ON oi.order_id=o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.product_id,p.product_name
ORDER BY product_revenue DESC LIMIT 10;

-- 07. Category performance
SELECT c.category_name, SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.line_total),2) AS revenue
FROM order_items oi JOIN products p ON oi.product_id=p.product_id
JOIN categories c ON p.category_id=c.category_id
JOIN orders o ON oi.order_id=o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY c.category_name ORDER BY revenue DESC;

-- 08. Gross profit by product (estimated using unit cost)
SELECT p.product_name,
       ROUND(SUM(oi.line_total - (oi.quantity*p.unit_cost)),2) AS estimated_gross_profit
FROM order_items oi JOIN products p ON oi.product_id=p.product_id
JOIN orders o ON oi.order_id=o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.product_id,p.product_name
ORDER BY estimated_gross_profit DESC LIMIT 15;

-- 09. Gross margin by category
SELECT c.category_name,
       ROUND(SUM(oi.line_total - oi.quantity*p.unit_cost),2) AS gross_profit,
       ROUND(100*SUM(oi.line_total - oi.quantity*p.unit_cost)/NULLIF(SUM(oi.line_total),0),2) AS gross_margin_pct
FROM order_items oi JOIN products p ON oi.product_id=p.product_id
JOIN categories c ON p.category_id=c.category_id
JOIN orders o ON oi.order_id=o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY c.category_name ORDER BY gross_profit DESC;

-- 10. Customer segment performance
SELECT c.customer_segment, COUNT(DISTINCT o.customer_id) AS customers,
       COUNT(o.order_id) AS orders, ROUND(SUM(o.order_total),2) AS revenue,
       ROUND(AVG(o.order_total),2) AS avg_order_value
FROM customers c JOIN orders o ON c.customer_id=o.customer_id
WHERE o.order_status <> 'Cancelled'
GROUP BY c.customer_segment ORDER BY revenue DESC;

-- 11. Top 20 customers by lifetime value
SELECT c.customer_id,c.customer_name,COUNT(o.order_id) AS orders,
       ROUND(SUM(o.order_total),2) AS lifetime_value
FROM customers c JOIN orders o ON c.customer_id=o.customer_id
WHERE o.order_status <> 'Cancelled'
GROUP BY c.customer_id,c.customer_name
ORDER BY lifetime_value DESC LIMIT 20;

-- 12. Repeat customer rate
WITH customer_orders AS (
    SELECT customer_id, COUNT(*) AS order_count
    FROM orders WHERE order_status <> 'Cancelled'
    GROUP BY customer_id
)
SELECT COUNT(*) AS purchasing_customers,
       SUM(order_count > 1) AS repeat_customers,
       ROUND(100*SUM(order_count > 1)/COUNT(*),2) AS repeat_customer_rate_pct
FROM customer_orders;

-- 13. First-time vs returning customer revenue by month
WITH ranked_orders AS (
    SELECT order_id,customer_id,order_date,order_total,
           ROW_NUMBER() OVER(PARTITION BY customer_id ORDER BY order_date,order_id) AS order_rank
    FROM orders WHERE order_status <> 'Cancelled'
)
SELECT DATE_FORMAT(order_date,'%Y-%m') AS sales_month,
       CASE WHEN order_rank=1 THEN 'First-time' ELSE 'Returning' END AS customer_type,
       ROUND(SUM(order_total),2) AS revenue
FROM ranked_orders
GROUP BY sales_month,customer_type ORDER BY sales_month,customer_type;

-- 14. Average days between customer orders
WITH gaps AS (
    SELECT customer_id, DATEDIFF(order_date,
           LAG(order_date) OVER(PARTITION BY customer_id ORDER BY order_date,order_id)) AS days_between
    FROM orders WHERE order_status <> 'Cancelled'
)
SELECT ROUND(AVG(days_between),1) AS avg_days_between_orders
FROM gaps WHERE days_between IS NOT NULL;

-- 15. Payment method mix
SELECT payment_method,COUNT(*) AS transactions,
       ROUND(SUM(amount),2) AS payment_value,
       ROUND(100*COUNT(*)/SUM(COUNT(*)) OVER(),2) AS transaction_share_pct
FROM payments WHERE payment_status='Paid'
GROUP BY payment_method ORDER BY transactions DESC;

-- 16. Cancellation rate by month
SELECT DATE_FORMAT(order_date,'%Y-%m') AS sales_month,
       COUNT(*) AS total_orders,
       SUM(order_status='Cancelled') AS cancelled_orders,
       ROUND(100*SUM(order_status='Cancelled')/COUNT(*),2) AS cancellation_rate_pct
FROM orders GROUP BY sales_month ORDER BY sales_month;

-- 17. Return rate by product category
SELECT c.category_name,COUNT(DISTINCT r.return_id) AS returns,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(100*COUNT(DISTINCT r.return_id)/NULLIF(COUNT(DISTINCT o.order_id),0),2) AS return_rate_pct
FROM orders o JOIN order_items oi ON o.order_id=oi.order_id
JOIN products p ON oi.product_id=p.product_id
JOIN categories c ON p.category_id=c.category_id
LEFT JOIN returns r ON o.order_id=r.order_id
WHERE o.order_status='Delivered'
GROUP BY c.category_name ORDER BY return_rate_pct DESC;

-- 18. Return reasons
SELECT return_reason,COUNT(*) AS return_count,
       ROUND(SUM(refund_amount),2) AS refunds
FROM returns GROUP BY return_reason ORDER BY return_count DESC;

-- 19. Discount impact: average line revenue and units
SELECT CASE WHEN discount_pct=0 THEN 'No discount'
            WHEN discount_pct<=0.10 THEN '1-10%'
            WHEN discount_pct<=0.15 THEN '11-15%' ELSE '16-20%' END AS discount_band,
       SUM(quantity) AS units_sold,ROUND(SUM(line_total),2) AS revenue,
       ROUND(AVG(line_total),2) AS avg_line_value
FROM order_items GROUP BY discount_band ORDER BY MIN(discount_pct);

-- 20. Product ranking within each category
WITH product_sales AS (
    SELECT p.product_id,p.product_name,c.category_name,SUM(oi.line_total) AS revenue
    FROM order_items oi JOIN products p ON oi.product_id=p.product_id
    JOIN categories c ON p.category_id=c.category_id
    JOIN orders o ON oi.order_id=o.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY p.product_id,p.product_name,c.category_name
)
SELECT *,DENSE_RANK() OVER(PARTITION BY category_name ORDER BY revenue DESC) AS category_rank
FROM product_sales;

-- 21. Top 3 products per category
WITH ranked AS (
    SELECT p.product_name,c.category_name,SUM(oi.line_total) AS revenue,
           DENSE_RANK() OVER(PARTITION BY c.category_name ORDER BY SUM(oi.line_total) DESC) AS rnk
    FROM order_items oi JOIN products p ON oi.product_id=p.product_id
    JOIN categories c ON p.category_id=c.category_id
    JOIN orders o ON oi.order_id=o.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY p.product_id,p.product_name,c.category_name
)
SELECT category_name,product_name,ROUND(revenue,2) AS revenue
FROM ranked WHERE rnk<=3 ORDER BY category_name,rnk;

-- 22. Running monthly revenue total
WITH monthly AS (
    SELECT DATE_FORMAT(order_date,'%Y-%m') AS sales_month,SUM(order_total) AS revenue
    FROM orders WHERE order_status <> 'Cancelled'
    GROUP BY DATE_FORMAT(order_date,'%Y-%m')
)
SELECT sales_month,ROUND(revenue,2) AS monthly_revenue,
       ROUND(SUM(revenue) OVER(ORDER BY sales_month),2) AS cumulative_revenue
FROM monthly ORDER BY sales_month;

-- 23. Month-over-month revenue change
WITH monthly AS (
    SELECT DATE_FORMAT(order_date,'%Y-%m') AS sales_month,SUM(order_total) AS revenue
    FROM orders WHERE order_status <> 'Cancelled'
    GROUP BY DATE_FORMAT(order_date,'%Y-%m')
), compare_months AS (
    SELECT sales_month,revenue,LAG(revenue) OVER(ORDER BY sales_month) AS previous_month
    FROM monthly
)
SELECT sales_month,ROUND(revenue,2) AS revenue,
       ROUND(revenue-previous_month,2) AS mom_change,
       ROUND(100*(revenue-previous_month)/NULLIF(previous_month,0),2) AS mom_growth_pct
FROM compare_months ORDER BY sales_month;

-- 24. Customers with no orders
SELECT c.customer_id,c.customer_name,c.city
FROM customers c LEFT JOIN orders o ON c.customer_id=o.customer_id
WHERE o.order_id IS NULL;

-- 25. Customers who signed up but have not purchased within 30 days
SELECT c.customer_id,c.customer_name,c.signup_date
FROM customers c
LEFT JOIN orders o ON c.customer_id=o.customer_id
 AND o.order_date BETWEEN c.signup_date AND DATE_ADD(c.signup_date,INTERVAL 30 DAY)
WHERE o.order_id IS NULL;

-- 26. Order basket size
SELECT ROUND(AVG(item_count),2) AS avg_distinct_products_per_order,
       ROUND(AVG(unit_count),2) AS avg_units_per_order
FROM (
    SELECT order_id,COUNT(*) AS item_count,SUM(quantity) AS unit_count
    FROM order_items GROUP BY order_id
) x;

-- 27. Frequently purchased product pairs
SELECT p1.product_name AS product_a,p2.product_name AS product_b,
       COUNT(DISTINCT oi1.order_id) AS orders_together
FROM order_items oi1
JOIN order_items oi2 ON oi1.order_id=oi2.order_id AND oi1.product_id<oi2.product_id
JOIN products p1 ON oi1.product_id=p1.product_id
JOIN products p2 ON oi2.product_id=p2.product_id
GROUP BY p1.product_name,p2.product_name
HAVING COUNT(DISTINCT oi1.order_id)>=8
ORDER BY orders_together DESC LIMIT 20;

-- 28. Revenue contribution by category (Pareto-style)
WITH category_revenue AS (
    SELECT c.category_name,SUM(oi.line_total) AS revenue
    FROM order_items oi JOIN products p ON oi.product_id=p.product_id
    JOIN categories c ON p.category_id=c.category_id
    JOIN orders o ON oi.order_id=o.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY c.category_name
)
SELECT category_name,ROUND(revenue,2) AS revenue,
       ROUND(100*revenue/SUM(revenue) OVER(),2) AS revenue_share_pct,
       ROUND(100*SUM(revenue) OVER(ORDER BY revenue DESC)/SUM(revenue) OVER(),2) AS cumulative_share_pct
FROM category_revenue ORDER BY revenue DESC;

-- 29. Revenue and estimated gross profit by brand
SELECT p.brand,ROUND(SUM(oi.line_total),2) AS revenue,
       ROUND(SUM(oi.line_total-oi.quantity*p.unit_cost),2) AS gross_profit
FROM order_items oi JOIN products p ON oi.product_id=p.product_id
JOIN orders o ON oi.order_id=o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.brand ORDER BY gross_profit DESC;

-- 30. Monthly new customer acquisition
SELECT DATE_FORMAT(signup_date,'%Y-%m') AS signup_month,
       COUNT(*) AS new_customers
FROM customers GROUP BY signup_month ORDER BY signup_month;

-- 31. Customer cohort by signup year and first purchase year
WITH first_purchase AS (
    SELECT customer_id,MIN(order_date) AS first_order_date
    FROM orders WHERE order_status <> 'Cancelled' GROUP BY customer_id
)
SELECT YEAR(c.signup_date) AS signup_year,YEAR(fp.first_order_date) AS first_purchase_year,
       COUNT(*) AS customers
FROM customers c JOIN first_purchase fp ON c.customer_id=fp.customer_id
GROUP BY signup_year,first_purchase_year ORDER BY signup_year,first_purchase_year;

-- 32. Payment failure rate by method
SELECT payment_method,COUNT(*) AS attempts,
       SUM(payment_status='Failed') AS failed_attempts,
       ROUND(100*SUM(payment_status='Failed')/COUNT(*),2) AS failure_rate_pct
FROM payments GROUP BY payment_method ORDER BY failure_rate_pct DESC;

-- 33. Orders above the overall average order value
SELECT order_id,customer_id,order_date,order_total
FROM orders
WHERE order_status <> 'Cancelled'
  AND order_total > (SELECT AVG(order_total) FROM orders WHERE order_status <> 'Cancelled')
ORDER BY order_total DESC;

-- 34. Create a reusable monthly sales view
CREATE OR REPLACE VIEW vw_monthly_sales AS
SELECT DATE_FORMAT(order_date,'%Y-%m') AS sales_month,
       COUNT(*) AS order_count,ROUND(SUM(order_total),2) AS revenue,
       ROUND(AVG(order_total),2) AS avg_order_value
FROM orders WHERE order_status <> 'Cancelled'
GROUP BY DATE_FORMAT(order_date,'%Y-%m');

-- 35. Query the view
SELECT * FROM vw_monthly_sales ORDER BY sales_month;

-- 36. Create a reusable product profitability view
CREATE OR REPLACE VIEW vw_product_profitability AS
SELECT p.product_id,p.product_name,c.category_name,p.brand,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.line_total),2) AS revenue,
       ROUND(SUM(oi.line_total-oi.quantity*p.unit_cost),2) AS estimated_gross_profit,
       ROUND(100*SUM(oi.line_total-oi.quantity*p.unit_cost)/NULLIF(SUM(oi.line_total),0),2) AS gross_margin_pct
FROM order_items oi JOIN products p ON oi.product_id=p.product_id
JOIN categories c ON p.category_id=c.category_id
JOIN orders o ON oi.order_id=o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.product_id,p.product_name,c.category_name,p.brand;

-- 37. Stored procedure: sales summary for a selected date range
DELIMITER //
CREATE PROCEDURE sp_sales_summary(IN p_start_date DATE, IN p_end_date DATE)
BEGIN
    SELECT COUNT(*) AS orders,
           ROUND(SUM(order_total),2) AS revenue,
           ROUND(AVG(order_total),2) AS average_order_value
    FROM orders
    WHERE order_status <> 'Cancelled'
      AND order_date BETWEEN p_start_date AND p_end_date;
END //
DELIMITER ;

-- Example:
-- CALL sp_sales_summary('2025-01-01','2025-12-31');

-- 38. Data quality checks: orphan / invalid business records
SELECT 'orders_without_customer' AS check_name,COUNT(*) AS issue_count
FROM orders o LEFT JOIN customers c ON o.customer_id=c.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT 'order_items_without_order',COUNT(*)
FROM order_items oi LEFT JOIN orders o ON oi.order_id=o.order_id
WHERE o.order_id IS NULL
UNION ALL
SELECT 'negative_order_totals',COUNT(*) FROM orders WHERE order_total<0
UNION ALL
SELECT 'invalid_quantities',COUNT(*) FROM order_items WHERE quantity<=0;
