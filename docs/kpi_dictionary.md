# KPI Dictionary

One exact definition for every metric in this project, so every query, model and dashboard calculates them the same way. Column names refer to the raw KKBox tables. Money is in New Taiwan dollars (NTD).

Items marked **Check in M2** are assumptions to confirm against the data during profiling. If the data proves one wrong, the definition gets updated here first.

| KPI | One-line definition | Grain |
|---|---|---|
| Active subscribers | Unique subscribers with a paid membership covering a given date | Per date (usually month end) |
| Churn rate | Share of subscribers whose plan expired in a month and who didn't renew within 30 days | Per expiration month |
| Renewal rate | 1 − churn rate, on the same group | Per expiration month |
| MRR | Monthly-equivalent revenue from all active subscriptions | Per month |
| ARPU | MRR divided by active paying subscribers | Per month |
| Customer lifetime value | Expected revenue from a subscriber over their whole lifetime | Per segment |
| Discount rate | Share of transactions paid below list price | Per month |
| Auto-renew share | Share of active subscribers set to auto-renew | Per date (usually month end) |
| Revenue at risk | Expected monthly revenue lost from subscribers likely to churn | Per month, per risk group |
| Cohort retention | Share of a starting month's subscribers still active k months later | Per starting month × months since start |

## Active Subscribers

Active subscribers is the number of unique user IDs (`msno`) that have a paid membership covering a given date.

Formula: count of distinct `msno` where the subscriber's latest transaction on or before date *d* has `membership_expire_date` ≥ *d*.

Grain: one number per date. It is a service-wide snapshot, not a per-user metric, so it must always be reported with its date. Monthly reports use the last day of the month.

Source Tables: `transactions`, `transactions_v2`

Edge Cases:
- Subscriptions are renewed or end throughout the month, so this number moves every day. Always state the date it was measured on.
- A subscriber can have several transactions on the same day or overlapping plans. They still count once, because it's a count of distinct IDs.
- **Check in M2:** how cancellation transactions (`is_cancel` = 1) change the expiration date, and whether rows where `membership_expire_date` is before `transaction_date` exist and what they mean.

## Churn Rate

Churn rate is the share of subscribers whose plan expired in a given month who did not start a new paid subscription within 30 days after it expired. This is the same definition KKBox used for the competition.

Formula: (subscribers whose membership expired in month *m* and had no new transaction extending their membership within 30 days after expiring) ÷ (all subscribers whose membership expired in month *m*)

Grain: one number per expiration month, which can be split by plan length, auto-renew, city and other segments.

Source Tables: `transactions`, `transactions_v2`

Edge Cases:
- The denominator is only subscribers whose plan expired that month, not everyone. Someone whose plan runs until next month couldn't have churned yet.
- Renewing on day 30 counts as retained. Renewing on day 31 counts as churned, even though they came back.
- Renewing before the plan expires counts as retained.
- A subscriber is counted once per expiration month, using their last expiration date in that month.
- The data ends on 2017-03-31, so plans that expire in the last 30 days of the data can't be labeled yet. Those months are left out of churn rate (this is called right censoring).
- **Check in M2:** whether a cancellation counts as churn. Cancelling and then subscribing again within 30 days should count as retained.

## Renewal Rate

Renewal rate is the share of subscribers whose plan expired in a given month who renewed within 30 days.

Formula: 1 − churn rate, using the same group of subscribers.

Grain: one number per expiration month.

Source Tables: `transactions`, `transactions_v2`

Edge Cases:
- Includes both automatic and manual renewals. Splitting by `is_auto_renew` shows which is which.
- Always reported on the same group as churn rate, so the two add up to 100%.

## MRR (Monthly Recurring Revenue)

MRR is the monthly-equivalent revenue from every subscription active in a month. A 90-day plan paid once counts as one month's share of its price each month, not the full amount in the month it was paid.

Formula: sum over subscriptions active at month end of `actual_amount_paid` ÷ `payment_plan_days` × 30

Grain: one number per month.

Source Tables: `transactions`, `transactions_v2`

Edge Cases:
- Spreading long plans over months is what makes MRR different from cash received. Cash received is just the sum of `actual_amount_paid` by transaction date.
- Plans with `payment_plan_days` = 0 can't be divided. **Check in M2** how many there are.
- Free or zero-paid plans add 0 to MRR but still count as active subscribers.

## ARPU (Average Revenue Per User)

Average Revenue Per User is the average monthly revenue generated per subscriber.

Formula: MRR for the month ÷ active paying subscribers at month end.

Grain: one number per month, which can be split by segment. It is a service-wide average, not a per-user number.

Source Tables: `transactions`, `transactions_v2`

Edge Cases:
- There is both an ARPU over all active subscribers, paying and non-paying, and one over paying subscribers only. This project uses paying subscribers only (`actual_amount_paid` > 0), and every report should say so.

## Customer Lifetime Value (CLV)

Customer lifetime value is the total revenue a subscriber is expected to bring in before they churn.

Formula (core version): ARPU ÷ monthly churn rate. 1 ÷ churn rate is the expected number of months a subscriber stays, so this is monthly revenue × expected months.

Grain: per segment (for example plan length or auto-renew), not per individual subscriber.

Source Tables: built from MRR, ARPU and churn rate.

Edge Cases:
- The simple formula assumes churn rate stays the same over a subscriber's whole life. In reality, new subscribers usually churn more than long-time ones.
- Extension (M11): survival analysis gives a better estimate of expected lifetime.
- Uses revenue, not profit, because there is no cost data.

## Discount Rate

Discount rate is the share of transactions where the subscriber paid less than the plan's list price.

Formula: count of transactions where `actual_amount_paid` < `plan_list_price` ÷ count of all transactions with `plan_list_price` > 0

Grain: one number per month (by transaction date), which can be split by plan length.

Source Tables: `transactions`, `transactions_v2`

Edge Cases:
- Rows where `plan_list_price` = 0 are left out because they can't be discounted.
- **Check in M2:** rows where `actual_amount_paid` is greater than `plan_list_price`.

## Auto-Renew Share

Auto-renew share is the share of active subscribers whose current plan is set to renew automatically.

Formula: active subscribers whose latest transaction has `is_auto_renew` = 1 ÷ all active subscribers

Grain: one number per date (usually month end).

Source Tables: `transactions`, `transactions_v2`

Edge Cases:
- Uses the latest transaction only, because a subscriber can turn auto-renew on or off between plans.

## Revenue at Risk

Revenue at risk is the monthly revenue the business is expected to lose from subscribers whose plans expire next month.

Formula: sum over subscribers expiring next month of (churn probability from the churn model × that subscriber's monthly-equivalent price)

Grain: per month, split by churn-risk group (high, medium, low).

Source Tables: the churn model's scores (M9) and `transactions`

Edge Cases:
- Only as good as the model's calibration: if the model says 30% chance, about 30% of those subscribers should really churn. This is checked in M9.

## Cohort Retention

Cohort retention is the share of subscribers who started in a given month that are still active a given number of months later.

Formula: active subscribers at the end of month *c* + *k* whose first paid transaction was in month *c* ÷ all subscribers whose first paid transaction was in month *c*

Grain: one number per starting month (cohort) × months since start.

Source Tables: `transactions`, `transactions_v2`

Edge Cases:
- A subscriber who leaves and comes back counts as active again in the months they're back.
- Cohorts that start near the end of the data have fewer months to follow, so their later cells are blank, not zero.
- The data starts in 2015, so subscribers who joined before then show up with a wrong "first" month. **Check in M2** against `registration_init_time` in `members`.
