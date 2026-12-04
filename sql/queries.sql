-- PesaPap schema:
-- users(user_id PK, signup_date, county, acquisition_channel)
-- transactions(txn_id PK, user_id FK -> users.user_id, txn_date, product, amount)
-- experiment(user_id PK/FK -> users.user_id, group, converted)
-- amount is transaction value, not company revenue.

-- Validation: row counts and orphan transaction check
SELECT (SELECT COUNT(*) FROM users) AS users_rows,
       (SELECT COUNT(*) FROM transactions) AS transaction_rows,
       (SELECT COUNT(*) FROM experiment) AS experiment_rows,
       (SELECT COUNT(*) FROM transactions t LEFT JOIN users u ON t.user_id=u.user_id
        WHERE u.user_id IS NULL) AS orphan_transactions;

-- (a) Ten highest-value transactions
SELECT txn_id, user_id, txn_date, product, amount
FROM transactions ORDER BY amount DESC LIMIT 10;

-- (b) Transaction value, count and average transaction value by product
SELECT product, SUM(amount) AS transaction_value, COUNT(*) AS transaction_count,
       AVG(amount) AS average_transaction_value
FROM transactions GROUP BY product ORDER BY transaction_value DESC;

-- (c) Products with more than 200 transactions
SELECT product, COUNT(*) AS transaction_count
FROM transactions GROUP BY product HAVING COUNT(*) > 200
ORDER BY transaction_count DESC;

-- (d) Rank products by transaction value
SELECT product, SUM(amount) AS transaction_value,
       RANK() OVER (ORDER BY SUM(amount) DESC) AS value_rank
FROM transactions GROUP BY product ORDER BY value_rank;

-- (e) CASE WHEN transaction-size groups; illustrative fixed bands
WITH labelled AS (
 SELECT CASE WHEN amount >= 1500 THEN 'Large'
             WHEN amount >= 500 THEN 'Medium' ELSE 'Small' END AS size_band
 FROM transactions
)
SELECT size_band, COUNT(*) AS transaction_count
FROM labelled GROUP BY size_band
ORDER BY CASE size_band WHEN 'Small' THEN 1 WHEN 'Medium' THEN 2 ELSE 3 END;

-- (f) Monthly transaction value and month-over-month change (CTE + LAG)
WITH monthly AS (
 SELECT strftime('%Y-%m', txn_date) AS month, SUM(amount) AS transaction_value
 FROM transactions GROUP BY strftime('%Y-%m', txn_date)
), lagged AS (
 SELECT month, transaction_value,
        LAG(transaction_value) OVER (ORDER BY month) AS previous_month_value
 FROM monthly
)
SELECT month, transaction_value, previous_month_value,
       transaction_value-previous_month_value AS absolute_change,
       100.0*(transaction_value-previous_month_value)/NULLIF(previous_month_value,0) AS growth_pct
FROM lagged ORDER BY month;

-- (g) RFM input metrics with CASE WHEN recency bands
WITH user_metrics AS (
 SELECT user_id, MAX(txn_date) AS last_txn_date, COUNT(*) AS frequency, SUM(amount) AS monetary
 FROM transactions GROUP BY user_id
), dated AS (
 SELECT user_id,
        CAST(julianday('2026-06-14')-julianday(last_txn_date) AS INTEGER) AS recency_days,
        frequency, monetary
 FROM user_metrics
)
SELECT user_id, recency_days, frequency, monetary,
       CASE WHEN recency_days <= 30 THEN 'Recent'
            WHEN recency_days <= 60 THEN 'Warm' ELSE 'Lapsed' END AS recency_band
FROM dated ORDER BY user_id;

-- (h) Cohort activity by signup cohort and months since signup
WITH cohorts AS (
 SELECT user_id, strftime('%Y-%m', signup_date) AS cohort_month FROM users
), activity AS (
 SELECT DISTINCT t.user_id, c.cohort_month,
        (CAST(strftime('%Y',t.txn_date) AS INTEGER)-CAST(substr(c.cohort_month,1,4) AS INTEGER))*12
        + CAST(strftime('%m',t.txn_date) AS INTEGER)-CAST(substr(c.cohort_month,6,2) AS INTEGER) AS cohort_index
 FROM transactions t JOIN cohorts c ON t.user_id=c.user_id
)
SELECT cohort_month, cohort_index, COUNT(DISTINCT user_id) AS active_users
FROM activity WHERE cohort_index >= 0
GROUP BY cohort_month, cohort_index ORDER BY cohort_month, cohort_index;
