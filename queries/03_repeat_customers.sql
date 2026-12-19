-- 03_repeat_customers.sql
-- Q3: Who are the repeat customers?
-- A person is identified by customer_unique_id (customer_id changes per order).
-- Repeat customer = 2 or more delivered orders. Spend = sum of item prices.
-- Run: sqlite3 data/olist.db ".read queries/03_repeat_customers.sql"

.headers on
.mode column

-- A TEMP view is a saved query that exists only while this script runs.
-- It lets the three queries below share one definition instead of repeating it.
CREATE TEMP VIEW customer_orders AS
SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id)            AS order_count,
    ROUND(COALESCE(SUM(oi.price), 0), 2)  AS total_spent,
    MIN(o.order_purchase_timestamp)       AS first_order,
    MAX(o.order_purchase_timestamp)       AS last_order
FROM orders o
JOIN customers c        ON c.customer_id = o.customer_id
LEFT JOIN order_items oi ON oi.order_id  = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id;

-- A. How many customers are repeat customers?
SELECT
    COUNT(*)                                            AS customers,
    SUM(CASE WHEN order_count >= 2 THEN 1 ELSE 0 END)   AS repeat_customers,
    ROUND(100.0 * SUM(CASE WHEN order_count >= 2 THEN 1 ELSE 0 END)
          / COUNT(*), 2)                                AS repeat_pct
FROM customer_orders;

-- B. How many orders do customers place?
SELECT order_count,
       COUNT(*) AS customers
FROM customer_orders
GROUP BY order_count
ORDER BY order_count;

-- C. The top 10 repeat customers, ranked with a window function.
SELECT
    ROW_NUMBER() OVER (ORDER BY order_count DESC, total_spent DESC) AS rnk,
    customer_unique_id,
    order_count,
    total_spent,
    date(first_order) AS first_order,
    date(last_order)  AS last_order
FROM customer_orders
WHERE order_count >= 2
ORDER BY rnk
LIMIT 10;

-- D. Stricter definition: orders placed on 2 or more different days.
-- Several orders on the same day are probably one shopping session split up,
-- so they should not count as a customer coming back.
WITH per_customer AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id)                       AS order_count,
        COUNT(DISTINCT date(o.order_purchase_timestamp)) AS order_days
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*)                                                      AS customers,
    SUM(CASE WHEN order_count >= 2 THEN 1 ELSE 0 END)             AS repeat_by_orders,
    SUM(CASE WHEN order_days  >= 2 THEN 1 ELSE 0 END)             AS repeat_by_days,
    ROUND(100.0 * SUM(CASE WHEN order_days >= 2 THEN 1 ELSE 0 END)
          / COUNT(*), 2)                                          AS repeat_pct_by_days
FROM per_customer;

-- FINDING:
-- Only 3.0% of customers (2,801 of 93,358) placed 2+ delivered orders, and about
-- 92% of those ordered exactly twice (2,573). Only 228 customers ordered 3+ times.
-- With a stricter definition (orders on 2+ different days) the share drops to
-- 2.16% (2,015 customers): about 28% of the "repeat" group placed all their
-- orders on one day, which looks like a split basket rather than a return visit.
-- Caveat: the data covers about two years, so the true repeat rate may be higher.