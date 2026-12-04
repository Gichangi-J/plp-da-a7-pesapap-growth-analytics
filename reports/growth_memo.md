# PesaPap Growth Memo

## Result
The deterministic synthetic dataset contains 3,000 users, 12,000 transactions and 3,000 experiment assignments. Group A conversion was 10.46% (151/1443); Group B conversion was 13.81% (215/1557), a relative lift of 31.96%. The chi-square test returned p = 0.005168. The approximate 95% confidence interval for the B−A conversion-rate difference is [1.01%, 5.67%].

## Impact
The analysis provides a synthetic baseline for transaction activity, product mix, customer-value segments and post-signup repeat transaction behaviour. The experiment estimates the onboarding conversion difference but does not measure downstream value.

## Recommendation
Use the experiment result as an initial decision signal, not an automatic full-rollout mandate. If the lift is positive and statistically supported, validate it with a controlled rollout and monitor downstream transaction activity. Before rollout, quantify incremental value per converted user and compare it with implementation, operating and support costs.

## Caveats
The data is synthetic and does not represent actual PesaPap customers. `amount` is transaction value, not accounting revenue or profit; no fees, margins or costs are supplied. RFM excludes users with no transactions. Future cohort cells beyond the observed transaction window are incomplete and must be excluded from loyalty conclusions. The confidence interval is an unpooled normal approximation.
