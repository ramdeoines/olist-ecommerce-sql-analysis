-- 02_delivery_time_vs_reviews.sql
-- Q2: How does delivery time affect review scores?
-- Delivery time = days from purchase to delivery, delivered orders only.
-- Run: sqlite3 data/olist.db ".read queries/02_delivery_time_vs_reviews.sql"

.headers on
.mode column

WITH order_review AS (
    -- One score per order: 547 orders have more than one review,
    -- so we average them to stop those orders being counted twice.
    SELECT order_id,
           AVG(review_score) AS review_score
    FROM order_reviews
    WHERE review_score IS NOT NULL
    GROUP BY order_id
),
delivery AS (
    SELECT order_id,
           julianday(order_delivered_customer_date)
             - julianday(order_purchase_timestamp) AS delivery_days
    FROM orders
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
)
SELECT
    CASE
        WHEN d.delivery_days < 8  THEN '1. under 8 days'
        WHEN d.delivery_days < 15 THEN '2. 8-14 days'
        WHEN d.delivery_days < 22 THEN '3. 15-21 days'
        ELSE                           '4. 22+ days'
    END                                  AS delivery_bucket,
    COUNT(*)                             AS orders,
    ROUND(AVG(r.review_score), 2)        AS avg_review_score,
    ROUND(MIN(d.delivery_days), 1)       AS min_days,
    ROUND(MAX(d.delivery_days), 1)       AS max_days
FROM delivery d
JOIN order_review r ON r.order_id = d.order_id
GROUP BY delivery_bucket
ORDER BY delivery_bucket;

-- Follow-up: late vs on time, measured against the date promised to the customer.
-- date() strips the time part: the estimate is stored as midnight, so without it
-- an order delivered at 3pm on the promised day would wrongly count as late.
-- ISO text dates compare correctly as plain text (year first, then month, then day).

WITH order_review AS (
    SELECT order_id,
           AVG(review_score) AS review_score
    FROM order_reviews
    WHERE review_score IS NOT NULL
    GROUP BY order_id
)
SELECT
    CASE
        WHEN date(o.order_delivered_customer_date)
           > date(o.order_estimated_delivery_date) THEN 'late'
        ELSE 'on time or early'
    END                           AS vs_promise,
    COUNT(*)                      AS orders,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM orders o
JOIN order_review r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY vs_promise;

-- FINDING:
-- Review scores fall as delivery time rises: 4.41 (under 8 days), 4.29 (8-14),
-- 4.10 (15-21), then a sharp drop to 3.01 for 22+ days.
-- Missing the promised date matters more than raw speed: the 6,381 late orders
-- (about 6.7% of the total) average 2.27, versus 4.29 for on time or early.
-- This is an association, not proof of cause (late orders may also be damaged or lost).