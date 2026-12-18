-- 03_clean_and_load.sql
-- Copies data from the raw_ tables into the typed tables.
-- Cleaning rules:
--   * blank text values ('') become NULL (via NULLIF)
--   * numeric columns are cast to INTEGER / REAL
--   * the source typos "lenght" are corrected in the products table
-- Run once, right after 02_create_tables.sql, on empty clean tables.
-- Parents are loaded before children so the foreign keys make sense.

INSERT INTO customers
SELECT customer_id,
       customer_unique_id,
       NULLIF(customer_zip_code_prefix, ''),
       NULLIF(customer_city, ''),
       NULLIF(customer_state, '')
FROM raw_customers;

INSERT INTO sellers
SELECT seller_id,
       NULLIF(seller_zip_code_prefix, ''),
       NULLIF(seller_city, ''),
       NULLIF(seller_state, '')
FROM raw_sellers;

INSERT INTO category_translation
SELECT product_category_name,
       NULLIF(product_category_name_english, '')
FROM raw_category_translation;

INSERT INTO products
SELECT product_id,
       NULLIF(product_category_name, ''),
       CAST(NULLIF(product_name_lenght, '') AS INTEGER),
       CAST(NULLIF(product_description_lenght, '') AS INTEGER),
       CAST(NULLIF(product_photos_qty, '') AS INTEGER),
       CAST(NULLIF(product_weight_g, '') AS INTEGER),
       CAST(NULLIF(product_length_cm, '') AS INTEGER),
       CAST(NULLIF(product_height_cm, '') AS INTEGER),
       CAST(NULLIF(product_width_cm, '') AS INTEGER)
FROM raw_products;

INSERT INTO orders
SELECT order_id,
       customer_id,
       NULLIF(order_status, ''),
       NULLIF(order_purchase_timestamp, ''),
       NULLIF(order_approved_at, ''),
       NULLIF(order_delivered_carrier_date, ''),
       NULLIF(order_delivered_customer_date, ''),
       NULLIF(order_estimated_delivery_date, '')
FROM raw_orders;

INSERT INTO order_items
SELECT order_id,
       CAST(order_item_id AS INTEGER),
       product_id,
       seller_id,
       NULLIF(shipping_limit_date, ''),
       CAST(NULLIF(price, '') AS REAL),
       CAST(NULLIF(freight_value, '') AS REAL)
FROM raw_order_items;

INSERT INTO order_payments
SELECT order_id,
       CAST(payment_sequential AS INTEGER),
       NULLIF(payment_type, ''),
       CAST(NULLIF(payment_installments, '') AS INTEGER),
       CAST(NULLIF(payment_value, '') AS REAL)
FROM raw_order_payments;

INSERT INTO order_reviews
SELECT review_id,
       order_id,
       CAST(NULLIF(review_score, '') AS INTEGER),
       NULLIF(review_comment_title, ''),
       NULLIF(review_comment_message, ''),
       NULLIF(review_creation_date, ''),
       NULLIF(review_answer_timestamp, '')
FROM raw_order_reviews;