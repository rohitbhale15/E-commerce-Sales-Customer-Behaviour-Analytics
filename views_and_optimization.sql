USE ecommerce_analytics;

-- 1. Create Reusable Executive KPI View
CREATE OR REPLACE VIEW vw_executive_sales_summary AS
SELECT 
    o.order_id,
    o.order_date,
    c.full_name AS customer_name,
    c.city,
    cat.category_name,
    p.product_name,
    oi.quantity,
    (oi.quantity * oi.unit_price) AS revenue,
    (oi.quantity * (oi.unit_price - p.cost_price)) AS profit,
    o.order_status
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
INNER JOIN categories cat ON p.category_id = cat.category_id;

-- Test the View
SELECT * FROM vw_executive_sales_summary LIMIT 10;

-- 2. Query Optimization: Check Execution Plan BEFORE Indexing
EXPLAIN SELECT * FROM orders WHERE order_status = 'Completed' AND order_date >= '2026-03-01';

-- 3. Add Composite & Lookup Indexes
CREATE INDEX idx_orders_status_date ON orders(order_status, order_date);
CREATE INDEX idx_order_items_product ON order_items(product_id);
CREATE INDEX idx_returns_product ON returns(product_id);

-- 4. Check Execution Plan AFTER Indexing (Notice 'type' changes from ALL to range/ref)
EXPLAIN SELECT * FROM orders WHERE order_status = 'Completed' AND order_date >= '2026-03-01';