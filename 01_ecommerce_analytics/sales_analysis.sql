-- E-commerce Sales Analysis Queries
-- Purpose: Analyze sales performance and trends
-- Author: Koushik Babu Guduru

-- Query 1: Monthly Sales Summary
SELECT 
    DATE_TRUNC('month', order_date) AS month,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS unique_customers,
    SUM(order_amount) AS total_revenue,
    AVG(order_amount) AS avg_order_value,
    SUM(order_amount) / COUNT(DISTINCT customer_id) AS revenue_per_customer
FROM orders
WHERE order_date >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH)
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month DESC;

-- Query 2: Top 10 Products by Revenue
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    COUNT(DISTINCT oi.order_id) AS orders_count,
    SUM(oi.quantity) AS units_sold,
    SUM(oi.quantity * oi.unit_price) AS total_revenue,
    ROUND(AVG(oi.unit_price), 2) AS avg_price,
    ROUND(SUM(oi.quantity * oi.unit_price) / SUM(oi.quantity), 2) AS weighted_avg_price
FROM products p
JOIN categories c ON p.category_id = c.category_id
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_date >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH)
GROUP BY p.product_id, p.product_name, c.category_name
ORDER BY total_revenue DESC
LIMIT 10;

-- Query 3: Customer Purchase Frequency Analysis
WITH customer_metrics AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        COUNT(DISTINCT o.order_id) AS purchase_frequency,
        SUM(o.order_amount) AS customer_lifetime_value,
        MAX(o.order_date) AS last_purchase_date,
        MIN(o.order_date) AS first_purchase_date,
        DATEDIFF(CURDATE(), MAX(o.order_date)) AS days_since_last_purchase
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.customer_name
)
SELECT 
    customer_id,
    customer_name,
    purchase_frequency,
    ROUND(customer_lifetime_value, 2) AS customer_lifetime_value,
    last_purchase_date,
    days_since_last_purchase,
    CASE 
        WHEN purchase_frequency >= 10 THEN 'High Value Customer'
        WHEN purchase_frequency >= 5 THEN 'Medium Value Customer'
        WHEN purchase_frequency >= 1 THEN 'Regular Customer'
        ELSE 'At Risk'
    END AS customer_segment
FROM customer_metrics
ORDER BY customer_lifetime_value DESC;

-- Query 4: Category Performance Dashboard
SELECT 
    c.category_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT oi.product_id) AS product_variety,
    SUM(oi.quantity) AS total_units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS category_revenue,
    ROUND(SUM(oi.quantity * oi.unit_price) / COUNT(DISTINCT o.order_id), 2) AS avg_revenue_per_order,
    ROUND((SUM(oi.quantity * oi.unit_price) / (SELECT SUM(order_amount) FROM orders WHERE order_date >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH))) * 100, 2) AS pct_of_total_revenue
FROM categories c
JOIN products p ON c.category_id = p.category_id
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_date >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH)
GROUP BY c.category_id, c.category_name
ORDER BY category_revenue DESC;

-- Query 5: Sales Trend with Year-over-Year Comparison
WITH monthly_sales AS (
    SELECT 
        YEAR(order_date) AS sales_year,
        MONTH(order_date) AS sales_month,
        SUM(order_amount) AS monthly_revenue,
        COUNT(DISTINCT order_id) AS monthly_orders
    FROM orders
    WHERE order_date >= DATE_SUB(CURDATE(), INTERVAL 24 MONTH)
    GROUP BY YEAR(order_date), MONTH(order_date)
)
SELECT 
    sales_month,
    MAX(CASE WHEN sales_year = YEAR(CURDATE()) THEN monthly_revenue ELSE 0 END) AS current_year_revenue,
    MAX(CASE WHEN sales_year = YEAR(CURDATE()) - 1 THEN monthly_revenue ELSE 0 END) AS prior_year_revenue,
    ROUND(((MAX(CASE WHEN sales_year = YEAR(CURDATE()) THEN monthly_revenue ELSE 0 END) - MAX(CASE WHEN sales_year = YEAR(CURDATE()) - 1 THEN monthly_revenue ELSE 0 END)) / MAX(CASE WHEN sales_year = YEAR(CURDATE()) - 1 THEN monthly_revenue ELSE 0 END)) * 100, 2) AS yoy_growth_pct
FROM monthly_sales
GROUP BY sales_month
ORDER BY sales_month;
