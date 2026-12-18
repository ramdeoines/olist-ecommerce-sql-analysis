-- 01_revenue_by_category.sql
-- Q1: Which product categories bring in the most revenue?
-- Revenue = sum of item price (excludes freight), delivered orders only.
-- Run: sqlite3 data/olist.db ".read queries/01_revenue_by_category.sql"

.headers on
.mode column

SELECT
    COALESCE(t.product_category_name_english,
             p.product_category_name,
             'unknown')                       AS category,
    COUNT(DISTINCT oi.order_id)               AS orders,
    ROUND(SUM(oi.price), 2)                   AS revenue,
    ROUND(100.0 * SUM(oi.price)
          / SUM(SUM(oi.price)) OVER (), 2)    AS pct_of_total
FROM order_items oi
JOIN orders   o ON o.order_id   = oi.order_id
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN category_translation t
       ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY revenue DESC
LIMIT 15;