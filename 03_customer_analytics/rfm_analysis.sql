-- RFM (Recency, Frequency, Monetary) Customer Segmentation
-- Purpose: Segment customers based on purchase behavior for targeted marketing
-- Author: Koushik Babu Guduru

-- RFM Analysis Query
WITH rfm_base AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        c.email,
        -- Recency: Days since last purchase
        DATEDIFF(CURDATE(), MAX(o.order_date)) AS recency_days,
        -- Frequency: Number of purchases
        COUNT(DISTINCT o.order_id) AS frequency_count,
        -- Monetary: Total spent
        SUM(o.order_amount) AS monetary_value,
        MAX(o.order_date) AS last_order_date,
        MIN(o.order_date) AS first_order_date
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.customer_name, c.email
),
rfm_quartiles AS (
    SELECT *,
        -- Recency: Lower is better, so we reverse the quartile ranking
        NTILE(4) OVER (ORDER BY recency_days DESC) AS r_quartile,
        -- Frequency: Higher is better
        NTILE(4) OVER (ORDER BY frequency_count ASC) AS f_quartile,
        -- Monetary: Higher is better
        NTILE(4) OVER (ORDER BY monetary_value ASC) AS m_quartile
    FROM rfm_base
),
rfm_scores AS (
    SELECT 
        customer_id,
        customer_name,
        email,
        recency_days,
        frequency_count,
        ROUND(monetary_value, 2) AS monetary_value,
        last_order_date,
        first_order_date,
        r_quartile,
        f_quartile,
        m_quartile,
        CONCAT(r_quartile, f_quartile, m_quartile) AS rfm_score
    FROM rfm_quartiles
)
SELECT 
    customer_id,
    customer_name,
    email,
    recency_days,
    frequency_count,
    monetary_value,
    rfm_score,
    CASE 
        WHEN rfm_score IN ('444', '443', '344', '343') THEN 'Champions'
        WHEN rfm_score IN ('441', '442', '341', '342') THEN 'Loyal Customers'
        WHEN rfm_score IN ('414', '413', '314', '313') THEN 'Potential Loyalists'
        WHEN rfm_score IN ('411', '412', '311', '312') THEN 'At Risk'
        WHEN rfm_score IN ('144', '143', '044', '043') THEN 'Need Attention'
        WHEN rfm_score IN ('141', '142', '041', '042') THEN 'About To Sleep'
        WHEN rfm_score IN ('114', '113', '014', '013') THEN 'Lost'
        ELSE 'Dormant'
    END AS customer_segment,
    CASE 
        WHEN rfm_score IN ('444', '443', '344', '343') THEN 'High Value - Engage & Retain'
        WHEN rfm_score IN ('441', '442', '341', '342') THEN 'Loyal - Reward & Cross-Sell'
        WHEN rfm_score IN ('414', '413', '314', '313') THEN 'Developing - Nurture Relationship'
        WHEN rfm_score IN ('411', '412', '311', '312') THEN 'At Risk - Win Back Campaign'
        WHEN rfm_score IN ('144', '143', '044', '043') THEN 'Need Attention - Reactivation'
        WHEN rfm_score IN ('141', '142', '041', '042') THEN 'About To Sleep - Special Offer'
        WHEN rfm_score IN ('114', '113', '014', '013') THEN 'Lost - Win Back Offer'
        ELSE 'Dormant - Long-term Nurture'
    END AS recommended_action
FROM rfm_scores
ORDER BY monetary_value DESC;

-- Count of customers by segment
SELECT 
    CASE 
        WHEN rfm_score IN ('444', '443', '344', '343') THEN 'Champions'
        WHEN rfm_score IN ('441', '442', '341', '342') THEN 'Loyal Customers'
        WHEN rfm_score IN ('414', '413', '314', '313') THEN 'Potential Loyalists'
        WHEN rfm_score IN ('411', '412', '311', '312') THEN 'At Risk'
        WHEN rfm_score IN ('144', '143', '044', '043') THEN 'Need Attention'
        WHEN rfm_score IN ('141', '142', '041', '042') THEN 'About To Sleep'
        WHEN rfm_score IN ('114', '113', '014', '013') THEN 'Lost'
        ELSE 'Dormant'
    END AS segment_name,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM rfm_scores), 2) AS segment_pct,
    ROUND(AVG(monetary_value), 2) AS avg_customer_value,
    ROUND(MAX(monetary_value), 2) AS max_customer_value,
    ROUND(MIN(monetary_value), 2) AS min_customer_value
FROM rfm_scores
GROUP BY segment_name
ORDER BY avg_customer_value DESC;
