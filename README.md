# Olist E-Commerce SQL Analysis

An analysis of about 100,000 Brazilian e-commerce orders (September 2016 to October 2018), done entirely in SQL with SQLite. It answers four business questions using multi-table joins, CTEs and window functions, and documents the data quality problems found along the way.

## Headline findings

- **Revenue is concentrated:** the top 5 product categories bring in about 40% of revenue, and the top 15 about 76%.
- **Late deliveries hurt reviews:** orders delivered after the promised date average a review score of 2.27, against 4.29 for on-time orders.
- **Very few customers come back:** only about 2 to 3% of customers ordered again.
- **Revenue grew through 2017 and then plateaued:** monthly revenue peaked at R$988k in November 2017 and stayed between R$826k and R$978k through 2018.

## Dataset

[Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle: 9 CSV files covering orders, customers, items, payments, reviews, products and sellers. The data is not stored in this repo. All money values are in Brazilian reais (R$). Please check the dataset's licence on its Kaggle page.

## Project structure

```
schema/     SQL to load, create and clean the tables (run in order)
queries/    One file per business question, plus data quality checks
docs/       Data quality findings and the decisions they led to
data/       CSV files and the database (not tracked by Git)
```

## How to reproduce

1. Download the dataset from Kaggle and put the 9 CSV files in a `data/` folder.
2. From the project root, build the database (SQLite 3.25 or newer is needed for window functions):

```
sqlite3 data/olist.db ".read schema/01_load_raw_data.sql"
sqlite3 data/olist.db ".read schema/02_create_tables.sql"
sqlite3 data/olist.db ".read schema/03_clean_and_load.sql"
```

3. Run any query file, for example:

```
sqlite3 data/olist.db ".read queries/01_revenue_by_category.sql"
```

## Approach

- **Two layers:** the CSVs are loaded untouched into `raw_` tables, then cleaned into typed tables with primary and foreign keys. The raw layer is never edited, so any cleaning step can be traced or redone.
- **Cleaning:** blank values become `NULL` (SQLite imports them as empty text, and casting an empty string to a number gives 0, which would silently distort averages). Numeric columns are cast to `INTEGER` or `REAL`, and the source typos (`lenght`) are corrected.
- **Data quality checks** ran before any analysis. Full details are in [`docs/data_quality_findings.md`](docs/data_quality_findings.md). The decisions that matter most:
  - Revenue and delivery questions use **delivered orders only** (about 97% of orders).
  - Review scores are averaged **per order**, because 547 orders have more than one review.
  - Customers are identified by `customer_unique_id`, because `customer_id` changes with every order.

## Questions and findings

### 1. Which product categories bring in the most revenue?

Query: [`queries/01_revenue_by_category.sql`](queries/01_revenue_by_category.sql). Revenue is the sum of item prices (freight excluded) for delivered orders.

| Category | Revenue (R$) | Share |
|---|---|---|
| health_beauty | 1,233,132 | 9.33% |
| watches_gifts | 1,166,177 | 8.82% |
| bed_bath_table | 1,023,435 | 7.74% |
| sports_leisure | 954,853 | 7.22% |
| computers_accessories | 888,725 | 6.72% |

**Finding:** total delivered revenue is about R$13.2M. The top 5 categories bring in about 40% of it and the top 15 about 76%. `watches_gifts` ranks second by revenue with far fewer orders than `bed_bath_table`, because its average order value is about twice as high (roughly R$212 against R$110).

Techniques: multi-table joins, `LEFT JOIN` with `COALESCE`, window function (`SUM() OVER ()`) for share of total.

### 2. How does delivery time affect review scores?

Query: [`queries/02_delivery_time_vs_reviews.sql`](queries/02_delivery_time_vs_reviews.sql).

| Delivery time | Orders | Avg review score |
|---|---|---|
| under 8 days | 33,539 | 4.41 |
| 8-14 days | 36,190 | 4.29 |
| 15-21 days | 15,264 | 4.10 |
| 22+ days | 10,831 | 3.01 |

| Against the promised date | Orders | Avg review score |
|---|---|---|
| late | 6,381 | 2.27 |
| on time or early | 89,443 | 4.29 |

**Finding:** scores fall gradually up to 21 days and then drop sharply for deliveries of 22 days or more. Missing the promised date matters more than raw speed: the 6,381 late orders (about 6.7%) average 2.27. This is an association, not proof of cause, since late orders may also be damaged or lost.

Techniques: CTEs, date arithmetic with `julianday()`, `CASE` bucketing, de-duplicating reviews before joining.

### 3. Who are the repeat customers?

Query: [`queries/03_repeat_customers.sql`](queries/03_repeat_customers.sql).

| Definition | Repeat customers | Share of 93,358 |
|---|---|---|
| 2 or more orders | 2,801 | 3.00% |
| Orders on 2 or more different days | 2,015 | 2.16% |

**Finding:** about 92% of repeat customers ordered exactly twice, and only 228 customers ordered three or more times. About 28% of the "2 or more orders" group placed all their orders on a single day, which looks like a split basket rather than a return visit, so the stricter definition is the better estimate. The data covers about two years, so the true repeat rate may be higher.

Techniques: grouping by the correct customer identifier, a temporary view, `ROW_NUMBER()`.

### 4. What is the month-over-month revenue trend?

Query: [`queries/04_monthly_revenue_trend.sql`](queries/04_monthly_revenue_trend.sql).

| Month | Orders | Revenue (R$) |
|---|---|---|
| 2017-01 | 750 | 111,798 |
| 2017-11 | 7,289 | 987,765 |
| 2017-12 | 5,513 | 726,033 |
| 2018-05 | 6,749 | 977,545 |
| 2018-08 | 6,351 | 838,577 |

**Finding:** revenue grew from R$112k in January 2017 to a peak of R$988k in November 2017 (up 52% on October, consistent with Black Friday), then fell 26% in December. In 2018 it plateaued between about R$826k and R$978k a month. August 2018 is about 51% above August 2017. The trend covers January 2017 to August 2018 only: earlier months have a handful of orders (and none in November 2016), and delivered orders stop after August 2018.

Techniques: `LAG()` for month-over-month change, running total with `SUM() OVER (ORDER BY ...)`, `strftime()`.

## Limitations

- Only delivered orders are analysed, so cancellations and unavailable orders are excluded.
- Payment data was not used: payments are recorded per order and cannot be split by product category, so item prices are used for revenue.
- The two-year window limits what can be said about customer loyalty.

## Skills demonstrated

Multi-table joins, aggregation, CTEs, window functions (`ROW_NUMBER`, `LAG`, running totals, share of total), data cleaning and validation in SQL, schema design with keys, and documenting analytical decisions.