-- 01_load_raw_data.sql
-- Loads the nine Olist CSV files into raw tables (all columns as text).
-- Run once on a fresh database, from the project root:
--   sqlite3 data/olist.db ".read schema/01_load_raw_data.sql"

.mode csv
.import data/olist_customers_dataset.csv customers
.import data/olist_orders_dataset.csv orders
.import data/olist_order_items_dataset.csv order_items
.import data/olist_order_payments_dataset.csv order_payments
.import data/olist_order_reviews_dataset.csv order_reviews
.import data/olist_products_dataset.csv products
.import data/olist_sellers_dataset.csv sellers
.import data/olist_geolocation_dataset.csv geolocation
.import data/product_category_name_translation.csv category_translation