USE olist_ecommerce;

-- 1. Check what the warning actually says
SHOW WARNINGS LIMIT 10;

-- 2. Check if dates in orders loaded properly
SELECT ORDER_ID, ORDER_STATUS, ORDER_PURCHASE_TIMESTAMP, ORDER_DELIVERED_CUSTOMER_DATE 
FROM olist_orders_dataset 
LIMIT 5;

-- 3. Check if dates & prices in order_items loaded properly
SELECT ORDER_ID, SHIPPING_LIMIT_DATE, PRICE, FREIGHT_VALUE 
FROM olist_order_items_dataset 
LIMIT 5;