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

-- FINDING:
-- Total delivered revenue is roughly R$13.2M. The top 5 categories bring in
-- about 40% of it, and the top 15 about 76%. health_beauty leads (9.3%).
-- watches_gifts is 2nd by revenue with far fewer orders than bed_bath_table,
-- because its average order value is about twice as high (about R$212 vs R$110).