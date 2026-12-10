USE ecommerce_analytics;

-- ============================================================
-- MODULE 1: SALES ANALYSIS (Trends, Growth, Running Totals, Moving Avg)
-- ============================================================

-- 1.1 Monthly Revenue, MoM Growth (LAG), Running Total & 3-Month Moving Average
WITH RECURSIVE month_series AS (
    SELECT DATE('2026-01-01') AS month_start
    UNION ALL
    SELECT DATE_ADD(month_start, INTERVAL 1 MONTH)
    FROM month_series
    WHERE month_start < '2026-06-01'
),
monthly_sales AS (
    SELECT 
        DATE_FORMAT(o.order_date, '%Y-%m-01') AS sales_month,
        SUM(oi.quantity * oi.unit_price) AS revenue,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m-01')
)
SELECT 
    DATE_FORMAT(ms.month_start, '%Y-%m') AS month,
    COALESCE(s.total_orders, 0) AS total_orders,
    COALESCE(s.revenue, 0) AS revenue,
    LAG(COALESCE(s.revenue, 0)) OVER (ORDER BY ms.month_start) AS prev_month_revenue,
    ROUND(
        (COALESCE(s.revenue, 0) - LAG(COALESCE(s.revenue, 0)) OVER (ORDER BY ms.month_start)) /
        NULLIF(LAG(COALESCE(s.revenue, 0)) OVER (ORDER BY ms.month_start), 0) * 100, 2
    ) AS mom_growth_pct,
    SUM(COALESCE(s.revenue, 0)) OVER (ORDER BY ms.month_start) AS running_total_revenue,
    ROUND(AVG(COALESCE(s.revenue, 0)) OVER (
        ORDER BY ms.month_start ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS moving_avg_3m
FROM month_series ms
LEFT JOIN monthly_sales s ON ms.month_start = s.sales_month;


-- ============================================================
-- MODULE 2: CUSTOMER ANALYSIS (New vs Repeat, Segmentation, CLV)
-- ============================================================

-- 2.1 Customer Segmentation & Lifetime Value (CLV) using CASE & DENSE_RANK
WITH customer_spend AS (
    SELECT 
        c.customer_id,
        c.full_name,
        c.city,
        COUNT(DISTINCT o.order_id) AS completed_orders,
        COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS total_spent
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id AND o.order_status = 'Completed'
    LEFT JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY c.customer_id, c.full_name, c.city
)
SELECT 
    customer_id,
    full_name,
    city,
    completed_orders,
    total_spent,
    CASE 
        WHEN completed_orders = 0 THEN 'No Completed Orders'
        WHEN completed_orders = 1 THEN 'One-Time Buyer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    CASE 
        WHEN total_spent >= 7000 THEN 'VIP'
        WHEN total_spent >= 3000 THEN 'Mid-Tier'
        ELSE 'Low-Tier'
    END AS value_segment,
    DENSE_RANK() OVER (ORDER BY total_spent DESC) AS spend_rank
FROM customer_spend;

-- 2.2 High-Value Customers Spending Above Average (Subquery + HAVING)
SELECT 
    c.customer_id,
    c.full_name,
    SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY c.customer_id, c.full_name
HAVING total_spent > (
    SELECT AVG(cust_total)
    FROM (
        SELECT SUM(oi2.quantity * oi2.unit_price) AS cust_total
        FROM orders o2
        INNER JOIN order_items oi2 ON o2.order_id = oi2.order_id
        WHERE o2.order_status = 'Completed'
        GROUP BY o2.customer_id
    ) avg_table
);


-- ============================================================
-- MODULE 3: PRODUCT ANALYSIS (Best-Selling & Low-Performing)
-- ============================================================

-- 3.1 Product Ranking Within Each Category (ROW_NUMBER & RANK)
WITH product_sales AS (
    SELECT 
        cat.category_name,
        p.product_name,
        COALESCE(SUM(oi.quantity), 0) AS units_sold,
        COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS total_revenue
    FROM products p
    INNER JOIN categories cat ON p.category_id = cat.category_id
    LEFT JOIN order_items oi ON p.product_id = oi.product_id
    LEFT JOIN orders o ON oi.order_id = o.order_id AND o.order_status = 'Completed'
    GROUP BY cat.category_name, p.product_name
)
SELECT 
    category_name,
    product_name,
    units_sold,
    total_revenue,
    ROW_NUMBER() OVER (PARTITION BY category_name ORDER BY total_revenue DESC) AS category_rank,
    RANK() OVER (ORDER BY total_revenue DESC) AS overall_rank
FROM product_sales;


-- ============================================================
-- MODULE 4: REVENUE & PROFITABILITY ANALYSIS (Margins & AOV)
-- ============================================================

-- 4.1 Category Profitability, Profit Margin % & Average Order Value (AOV)
SELECT 
    cat.category_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity * oi.unit_price) AS gross_revenue,
    SUM(oi.quantity * p.cost_price) AS total_cost,
    SUM(oi.quantity * (oi.unit_price - p.cost_price)) AS net_profit,
    ROUND(
        SUM(oi.quantity * (oi.unit_price - p.cost_price)) / 
        NULLIF(SUM(oi.quantity * oi.unit_price), 0) * 100, 2
    ) AS profit_margin_pct,
    ROUND(
        SUM(oi.quantity * oi.unit_price) / COUNT(DISTINCT o.order_id), 2
    ) AS avg_order_value
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
INNER JOIN categories cat ON p.category_id = cat.category_id
WHERE o.order_status = 'Completed'
GROUP BY cat.category_name
ORDER BY net_profit DESC;


-- ============================================================
-- MODULE 5: RETENTION ANALYSIS (Cohorts & Days Between Orders)
-- ============================================================

-- 5.1 Days Between Consecutive Orders per Customer (LEAD)
SELECT 
    customer_id,
    order_id,
    order_date,
    LEAD(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS next_order_date,
    DATEDIFF(
        LEAD(order_date) OVER (PARTITION BY customer_id ORDER BY order_date),
        order_date
    ) AS days_to_next_order
FROM orders
WHERE order_status = 'Completed';

-- 5.2 Customer Cohort Retention Table (First Purchase Month vs Subsequent Months)
WITH first_orders AS (
    SELECT 
        customer_id,
        MIN(DATE_FORMAT(order_date, '%Y-%m-01')) AS cohort_month
    FROM orders
    WHERE order_status = 'Completed'
    GROUP BY customer_id
),
cohort_activity AS (
    SELECT 
        f.cohort_month,
        TIMESTAMPDIFF(MONTH, f.cohort_month, DATE_FORMAT(o.order_date, '%Y-%m-01')) AS month_number,
        COUNT(DISTINCT o.customer_id) AS active_customers
    FROM first_orders f
    INNER JOIN orders o ON f.customer_id = o.customer_id
    WHERE o.order_status = 'Completed'
    GROUP BY f.cohort_month, month_number
)
SELECT 
    DATE_FORMAT(cohort_month, '%Y-%m') AS cohort,
    month_number,
    active_customers
FROM cohort_activity
ORDER BY cohort, month_number;


-- ============================================================
-- MODULE 6: RETURNS ANALYSIS (Return Rates & Patterns)
-- ============================================================

-- 6.1 Product Return Rate (Correlated Subquery + RIGHT JOIN demonstration)
SELECT 
    p.product_name,
    COUNT(oi.order_item_id) AS total_times_ordered,
    (SELECT COUNT(*) FROM returns r WHERE r.product_id = p.product_id) AS total_returns,
    ROUND(
        (SELECT COUNT(*) FROM returns r WHERE r.product_id = p.product_id) / 
        NULLIF(COUNT(oi.order_item_id), 0) * 100, 2
    ) AS return_rate_pct
FROM order_items oi
RIGHT JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY return_rate_pct DESC;