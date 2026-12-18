-- 00_data_quality_checks.sql
-- Exploration checks run before the business questions.
-- Run from the project root:
--   sqlite3 data/olist.db ".read queries/00_data_quality_checks.sql"

.headers on
.mode column

-- 1. What order statuses exist? (decides which orders count as revenue)
SELECT order_status, COUNT(*) AS orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- 2. Delivered orders that have no delivery date (would break delivery-time maths)
SELECT COUNT(*) AS delivered_without_date
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NULL;

-- 3. Is review_id really unique? (I left it out as a primary key on purpose)
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT review_id) AS distinct_review_ids
FROM order_reviews;

-- 4. Orders with more than one review (could duplicate rows in a join)
SELECT COUNT(*) AS orders_with_multiple_reviews
FROM (
    SELECT order_id
    FROM order_reviews
    GROUP BY order_id
    HAVING COUNT(*) > 1
);

-- 5. customer_id vs customer_unique_id (key for the repeat-customer question)
SELECT COUNT(*) AS customer_ids,
       COUNT(DISTINCT customer_unique_id) AS real_people
FROM customers;

-- 6. Products whose category has no English translation
SELECT COUNT(*) AS products_without_translation
FROM products p
LEFT JOIN category_translation t
       ON p.product_category_name = t.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND t.product_category_name IS NULL;

-- 7. Date range of the data (matters for the month-over-month trend)
SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order
FROM orders;