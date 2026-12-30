USE olist_ecommerce;

TRUNCATE TABLE olist_orders_dataset;

LOAD DATA LOCAL INFILE 'C:/My Space/My Project/Project_files/olist_orders_dataset.csv'
INTO TABLE olist_orders_dataset
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(ORDER_ID, CUSTOMER_ID, ORDER_STATUS, @v_purchase, @v_approved, @v_carrier, @v_customer, @v_estimated)
SET 
    ORDER_PURCHASE_TIMESTAMP = STR_TO_DATE(NULLIF(@v_purchase, ''), '%d-%m-%Y %H:%i'),
    ORDER_APPROVED_AT = STR_TO_DATE(NULLIF(@v_approved, ''), '%d-%m-%Y %H:%i'),
    ORDER_DELIVERED_CARRIER_DATE = STR_TO_DATE(NULLIF(@v_carrier, ''), '%d-%m-%Y %H:%i'),
    ORDER_DELIVERED_CUSTOMER_DATE = STR_TO_DATE(NULLIF(@v_customer, ''), '%d-%m-%Y %H:%i'),
    ORDER_ESTIMATED_DELIVERY_DATE = STR_TO_DATE(NULLIF(@v_estimated, ''), '%d-%m-%Y %H:%i');
    
    SELECT ORDER_ID, ORDER_PURCHASE_TIMESTAMP, ORDER_DELIVERED_CUSTOMER_DATE 
FROM olist_orders_dataset 
LIMIT 5;

SELECT churn_status, COUNT(*) AS customer_count 
FROM vw_customer_churn 
GROUP BY churn_status;