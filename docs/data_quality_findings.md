# Data quality findings

Checks run in `queries/00_data_quality_checks.sql` before analysis, and the decision each one led to.

| Check | Result | Decision |
|---|---|---|
| Order statuses | 96,478 of 99,441 orders are `delivered`; the rest are shipped, canceled, unavailable, invoiced, processing, created or approved | Revenue and delivery questions use **delivered orders only** (about 97% of the data). A canceled order is not revenue and a shipped one is not yet completed. |
| Delivered orders with no delivery date | 8 | Excluded from the delivery-time question, since a missing date cannot be subtracted. |
| Review IDs | 99,224 rows but only 98,410 distinct `review_id` values | `review_id` is not unique, so it is not used as a primary key. |
| Orders with more than one review | 547 | Collapse to one review score per order before joining, so these orders are not counted twice. |
| Customers | 99,441 `customer_id` values vs 96,096 distinct `customer_unique_id` values | Repeat customers are counted by `customer_unique_id`. A new `customer_id` is created for every order, so counting by it would find almost no repeat customers. |
| Products without an English category translation | 13 | Use a `LEFT JOIN` and fall back to the Portuguese name, so their revenue is not silently dropped. |
| Date range | 2016-09-04 to 2018-10-17 | The first and last months are likely incomplete. Checked before interpreting the monthly trend. |
| Product weights | 2 missing, 4 recorded as 0 | Blank values are converted to `NULL` during cleaning so they do not distort averages. The zeros come from the source data. |