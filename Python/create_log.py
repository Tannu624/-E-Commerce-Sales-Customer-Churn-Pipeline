import csv

data = [
    ["Table Name", "Total Row Count", "Issues Found", "Action Taken"],
    ["olist_orders_dataset", "99,441", "2,965 blank delivery dates on canceled/shipped orders; mixed timestamp formats", "Retained NULL delivery dates; standardized timestamps to YYYY-MM-DD HH:MM:SS; capitalized headers"],
    ["olist_customers_dataset", "99,441", "No duplicate customer_id or blank city/state values", "Verified unique customer_id; capitalized headers"],
    ["olist_products_dataset", "32,951", "610 blank product_category_name rows; missing dimension metrics on those rows", "Filled 610 blank categories with 'uncategorized'; retained NULL dimensions; capitalized headers"],
    ["olist_order_items_dataset", "112,650", "No negative prices or blank freight values; timestamp formatting needed", "Verified composite key (order_id + order_item_id); formatted shipping_limit_date; capitalized headers"],
    ["olist_order_reviews_dataset", "99,224", "Blank review_comment_title and review_comment_message on rating-only reviews", "Retained NULL comment fields; standardized review timestamps; capitalized headers"]
]

with open("Data_Quality_Log.csv", "w", newline="", encoding="utf-8") as f:
    writer = csv.writer(f)
    writer.writerows(data)

print("Success! Data_Quality_Log.csv created in your project folder.")
