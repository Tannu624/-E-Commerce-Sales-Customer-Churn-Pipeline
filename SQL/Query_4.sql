USE olist_ecommerce;

-- 1. Sales Summary View (Revenue, Freight, and Order Count by Month & Category)
CREATE OR REPLACE VIEW vw_sales_summary AS
SELECT 
    DATE_FORMAT(o.ORDER_PURCHASE_TIMESTAMP, '%Y-%m') AS order_month,
    YEAR(o.ORDER_PURCHASE_TIMESTAMP) AS order_year,
    MONTH(o.ORDER_PURCHASE_TIMESTAMP) AS month_num,
    COALESCE(p.PRODUCT_CATEGORY_NAME, 'uncategorized') AS product_category,
    o.ORDER_STATUS,
    COUNT(DISTINCT o.ORDER_ID) AS total_orders,
    COUNT(oi.ORDER_ITEM_ID) AS total_items_sold,
    ROUND(SUM(oi.PRICE), 2) AS total_revenue,
    ROUND(SUM(oi.FREIGHT_VALUE), 2) AS total_freight
FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi ON o.ORDER_ID = oi.ORDER_ID
LEFT JOIN olist_products_dataset p ON oi.PRODUCT_ID = p.PRODUCT_ID
GROUP BY 
    DATE_FORMAT(o.ORDER_PURCHASE_TIMESTAMP, '%Y-%m'),
    YEAR(o.ORDER_PURCHASE_TIMESTAMP),
    MONTH(o.ORDER_PURCHASE_TIMESTAMP),
    COALESCE(p.PRODUCT_CATEGORY_NAME, 'uncategorized'),
    o.ORDER_STATUS;

-- 2. Customer Churn View (Active vs At-Risk vs Churned based on Recency)
CREATE OR REPLACE VIEW vw_customer_churn AS
WITH max_date_cte AS (
    SELECT MAX(ORDER_PURCHASE_TIMESTAMP) AS max_order_date
    FROM olist_orders_dataset
),
customer_orders AS (
    SELECT 
        c.CUSTOMER_UNIQUE_ID,
        MAX(c.CUSTOMER_CITY) AS customer_city,
        MAX(c.CUSTOMER_STATE) AS customer_state,
        COUNT(DISTINCT o.ORDER_ID) AS total_orders,
        MIN(o.ORDER_PURCHASE_TIMESTAMP) AS first_purchase_date,
        MAX(o.ORDER_PURCHASE_TIMESTAMP) AS last_purchase_date,
        ROUND(SUM(oi.PRICE + oi.FREIGHT_VALUE), 2) AS total_spent
    FROM olist_customers_dataset c
    JOIN olist_orders_dataset o ON c.CUSTOMER_ID = o.CUSTOMER_ID
    LEFT JOIN olist_order_items_dataset oi ON o.ORDER_ID = oi.ORDER_ID
    WHERE o.ORDER_STATUS NOT IN ('canceled', 'unavailable')
    GROUP BY c.CUSTOMER_UNIQUE_ID
)
SELECT 
    co.CUSTOMER_UNIQUE_ID,
    co.customer_city,
    co.customer_state,
    co.total_orders,
    co.first_purchase_date,
    co.last_purchase_date,
    co.total_spent,
    DATEDIFF(m.max_order_date, co.last_purchase_date) AS days_since_last_order,
    CASE 
        WHEN DATEDIFF(m.max_order_date, co.last_purchase_date) <= 90 THEN 'Active'
        WHEN DATEDIFF(m.max_order_date, co.last_purchase_date) <= 180 THEN 'At-Risk'
        ELSE 'Churned'
    END AS churn_status
FROM customer_orders co
CROSS JOIN max_date_cte m;

-- 3. Delivery Performance View (On-Time vs Late Deliveries)
CREATE OR REPLACE VIEW vw_delivery_performance AS
SELECT 
    o.ORDER_ID,
    o.CUSTOMER_ID,
    c.CUSTOMER_UNIQUE_ID,
    c.CUSTOMER_STATE,
    o.ORDER_STATUS,
    o.ORDER_PURCHASE_TIMESTAMP,
    o.ORDER_DELIVERED_CUSTOMER_DATE,
    o.ORDER_ESTIMATED_DELIVERY_DATE,
    DATEDIFF(o.ORDER_DELIVERED_CUSTOMER_DATE, o.ORDER_PURCHASE_TIMESTAMP) AS actual_delivery_days,
    DATEDIFF(o.ORDER_DELIVERED_CUSTOMER_DATE, o.ORDER_ESTIMATED_DELIVERY_DATE) AS days_vs_estimate,
    CASE 
        WHEN o.ORDER_DELIVERED_CUSTOMER_DATE IS NULL THEN 'Not Delivered'
        WHEN o.ORDER_DELIVERED_CUSTOMER_DATE <= o.ORDER_ESTIMATED_DELIVERY_DATE THEN 'On-Time'
        ELSE 'Late'
    END AS delivery_status
FROM olist_orders_dataset o
JOIN olist_customers_dataset c ON o.CUSTOMER_ID = c.CUSTOMER_ID;

-- 4. Churn Drivers View (Linking Churn Status, Delivery Delays, and Review Scores)
CREATE OR REPLACE VIEW vw_churn_drivers AS
SELECT 
    cc.CUSTOMER_UNIQUE_ID,
    cc.customer_state,
    cc.churn_status,
    cc.days_since_last_order,
    cc.total_orders,
    cc.total_spent,
    dp.ORDER_ID,
    dp.delivery_status,
    dp.actual_delivery_days,
    dp.days_vs_estimate,
    r.REVIEW_SCORE,
    CASE 
        WHEN r.REVIEW_SCORE <= 2 THEN 'Low (1-2 Stars)'
        WHEN r.REVIEW_SCORE = 3 THEN 'Neutral (3 Stars)'
        WHEN r.REVIEW_SCORE >= 4 THEN 'High (4-5 Stars)'
        ELSE 'No Review'
    END AS review_sentiment
FROM vw_customer_churn cc
JOIN vw_delivery_performance dp ON cc.CUSTOMER_UNIQUE_ID = dp.CUSTOMER_UNIQUE_ID
LEFT JOIN olist_order_reviews_dataset r ON dp.ORDER_ID = r.ORDER_ID;