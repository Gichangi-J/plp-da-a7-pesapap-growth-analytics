# PesaPap Growth Analytics

## Overview
Analysis of synthetic PesaPap users, transactions and an onboarding experiment. The project includes SQLite validation and SQL queries, a KPI scorecard, experiment analysis, RFM segmentation and signup-cohort retention.

**Measurement warning:** `transactions.amount` is transaction value, not accounting revenue or profit. The supplied data has no fee, margin, quantity or cost fields.

## Files
- `generate_data.py` — supplied deterministic generator (seed 77).
- `data/` — generated CSV inputs (excluded from Git; regenerate with the script).
- `sql/queries.sql` — validation query and business questions (a–h).
- `pesapap_analysis.ipynb` — end-to-end notebook.
- `reports/growth_memo.md` — executive memo.
- `requirements.txt` — dependencies.

## Data model
| Table | Primary key | Foreign key | Description |
|---|---|---|---|
| users | user_id | — | Signup date, county, acquisition channel |
| transactions | txn_id | user_id → users.user_id | Date, product, transaction amount |
| experiment | user_id | user_id → users.user_id | Assigned group and conversion outcome |

## Run in Google Colab
1. Upload this project ZIP or place the files in your Google Drive.
2. Open `pesapap_analysis.ipynb` in Colab.
3. Run all cells from top to bottom. The notebook generates the CSVs, creates `pesapap.db`, and executes the analyses.

## Headline recommendation
Treat a positive onboarding conversion lift as an initial signal for a monitored rollout, not an automatic full launch. Compare incremental customer value with implementation and operating costs, and monitor downstream transaction activity. Use RFM and cohort results to guide retention and reactivation campaigns.

## Limitations
Data is synthetic; transaction value is not revenue. No units, transaction fees, margin, delivery cost or customer lifetime value are supplied. RFM excludes users with no transactions. Incomplete future cohort periods must not be interpreted as zero retention.
