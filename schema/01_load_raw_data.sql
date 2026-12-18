-- 01_load_raw_data.sql
-- Loads the nine Olist CSV files into raw tables (all columns as text).
-- Run once on a fresh database, from the project root:
--   sqlite3 data/olist.db ".read schema/01_load_raw_data.sql"

.mode csv
.import data/olist_customers_dataset.csv raw_customers
.import data/olist_orders_dataset.csv raw_orders
.import data/olist_order_items_dataset.csv raw_order_items
.import data/olist_order_payments_dataset.csv raw_order_payments
.import data/olist_order_reviews_dataset.csv raw_order_reviews
.import data/olist_products_dataset.csv raw_products
.import data/olist_sellers_dataset.csv raw_sellers
.import data/olist_geolocation_dataset.csv raw_geolocation
.import data/product_category_name_translation.csv raw_category_translation