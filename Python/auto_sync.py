import mysql.connector

# 1. MySQL se connect karein
conn = mysql.connector.connect(
    host="localhost",
    user="root",
    password="9876",  # <-- Yahan apna MySQL password likhein
    database="olist_ecommerce",
    allow_local_infile=True
)
cursor = conn.cursor()

folder = "C:/My Space/Project 1"

queries = [
    "SET GLOBAL local_infile = 1;",
    
    # Orders update
    "TRUNCATE TABLE olist_orders_dataset;",
    f"""LOAD DATA LOCAL INFILE '{folder}/olist_orders_dataset.csv'
        INTO TABLE olist_orders_dataset
        FIELDS TERMINATED BY ',' ENCLOSED BY '"'
        LINES TERMINATED BY '\\r\\n' IGNORE 1 ROWS
        (ORDER_ID, CUSTOMER_ID, ORDER_STATUS, @v_purchase, @v_approved, @v_carrier, @v_customer, @v_estimated)
        SET ORDER_PURCHASE_TIMESTAMP = NULLIF(@v_purchase, ''),
            ORDER_APPROVED_AT = NULLIF(@v_approved, ''),
            ORDER_DELIVERED_CARRIER_DATE = NULLIF(@v_carrier, ''),
            ORDER_DELIVERED_CUSTOMER_DATE = NULLIF(@v_customer, ''),
            ORDER_ESTIMATED_DELIVERY_DATE = NULLIF(@v_estimated, '');""",

    # Customers update
    "TRUNCATE TABLE olist_customers_dataset;",
    f"""LOAD DATA LOCAL INFILE '{folder}/olist_customers_dataset.csv'
        INTO TABLE olist_customers_dataset
        FIELDS TERMINATED BY ',' ENCLOSED BY '"'
        LINES TERMINATED BY '\\r\\n' IGNORE 1 ROWS;""",

    # Products update
    "TRUNCATE TABLE olist_products_dataset;",
    f"""LOAD DATA LOCAL INFILE '{folder}/olist_products_dataset.csv'
        INTO TABLE olist_products_dataset
        FIELDS TERMINATED BY ',' ENCLOSED BY '"'
        LINES TERMINATED BY '\\r\\n' IGNORE 1 ROWS
        (PRODUCT_ID, PRODUCT_CATEGORY_NAME, @v_name_len, @v_desc_len, @v_photos, @v_weight, @v_len, @v_height, @v_width)
        SET PRODUCT_NAME_LENGHT = NULLIF(@v_name_len, ''),
            PRODUCT_DESCRIPTION_LENGHT = NULLIF(@v_desc_len, ''),
            PRODUCT_PHOTOS_QTY = NULLIF(@v_photos, ''),
            PRODUCT_WEIGHT_G = NULLIF(@v_weight, ''),
            PRODUCT_LENGTH_CM = NULLIF(@v_len, ''),
            PRODUCT_HEIGHT_CM = NULLIF(@v_height, ''),
            PRODUCT_WIDTH_CM = NULLIF(@v_width, '');""",

    # Order Items update
    "TRUNCATE TABLE olist_order_items_dataset;",
    f"""LOAD DATA LOCAL INFILE '{folder}/olist_order_items_dataset.csv'
        INTO TABLE olist_order_items_dataset
        FIELDS TERMINATED BY ',' ENCLOSED BY '"'
        LINES TERMINATED BY '\\r\\n' IGNORE 1 ROWS;""",

    # Reviews update
    "TRUNCATE TABLE olist_order_reviews_dataset;",
    f"""LOAD DATA LOCAL INFILE '{folder}/olist_order_reviews_dataset.csv'
        INTO TABLE olist_order_reviews_dataset
        FIELDS TERMINATED BY ',' ENCLOSED BY '"'
        LINES TERMINATED BY '\\n' IGNORE 1 ROWS
        (REVIEW_ID, ORDER_ID, REVIEW_SCORE, REVIEW_COMMENT_TITLE, REVIEW_COMMENT_MESSAGE, @v_creation, @v_answer)
        SET REVIEW_CREATION_DATE = NULLIF(@v_creation, ''),
            REVIEW_ANSWER_TIMESTAMP = NULLIF(@v_answer, '');"""
]

for q in queries:
    cursor.execute(q)

conn.commit()
cursor.close()
conn.close()
print("Success! Saari CSV files MySQL mein auto-update ho gayi hain.")
