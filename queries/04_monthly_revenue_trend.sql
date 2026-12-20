-- 04_monthly_revenue_trend.sql
-- Q4: What is the month-over-month revenue trend?
-- Revenue = sum of item price, delivered orders, grouped by purchase month.
-- Run: sqlite3 data/olist.db ".read queries/04_monthly_revenue_trend.sql"

.headers on
.mode column

WITH monthly AS (
    SELECT
        strftime('%Y-%m', o.order_purchase_timestamp) AS month,
        COUNT(DISTINCT o.order_id)                    AS orders,
        ROUND(SUM(oi.price), 2)                       AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
      -- Only full months: 2016 has just 267 orders (Nov 2016 has none) and
      -- delivered orders stop after Aug 2018. Without this, LAG compares
      -- against near-empty months and produces meaningless percentages.
      AND o.order_purchase_timestamp >= '2017-01-01'
      AND o.order_purchase_timestamp <  '2018-09-01'
    GROUP BY month
)
SELECT
    month,
    orders,
    revenue,
    LAG(revenue) OVER (ORDER BY month)  AS prev_month_revenue,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
          / LAG(revenue) OVER (ORDER BY month), 1) AS mom_change_pct,
    ROUND(SUM(revenue) OVER (ORDER BY month), 2)    AS running_total
FROM monthly
ORDER BY month;

-- FINDING:
-- Monthly revenue grew from R$112k (Jan 2017) to a peak of R$988k in Nov 2017
-- (+52% on Oct, consistent with Black Friday), then fell 26% in Dec 2017.
-- In 2018 revenue plateaued between about R$826k and R$978k a month, with no
-- clear growth after early 2018. Aug 2018 is about 51% above Aug 2017.
-- Data notes: Sep 2016 to Dec 2016 are too thin to analyse (Nov 2016 has no
-- orders), and delivered orders stop after Aug 2018, so the trend uses
-- Jan 2017 to Aug 2018. Total delivered revenue matches Q1 (about R$13.2M).