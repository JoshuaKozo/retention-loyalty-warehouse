# Business Brief

## Stakeholder

The Director of Customer Retention at KKBox has asked for a clearer understanding of subscriber churn and how it affects the business. They own the retention budget (discounts, promotions and win-back campaigns) and need to know where that money will do the most good.

## Background

Churn rate is an important metric to track as it shows how many subscribers stop paying for the service. For this project a subscriber has churned if they don't renew within 30 days after their plan expires. This is a vital metric for any subscription based business as it is much cheaper to retain a customer than it is to acquire a new one, and a small drop in churn adds up to a lot of revenue over time.

## Business Questions:

1. What share of subscribers whose plan expires in a given month don't renew within 30 days, and how does that differ by plan length and auto-renew?
2. Do subscribers who paid a discounted price churn more often than those who paid full price?
3. What behaviors in the weeks before a plan expires (for example a drop in listening, payment method or tenure) best separate subscribers who churn from those who renew?
4. What share of subscribers are not on auto-renewal, and is that share growing or shrinking over time?
5. How much revenue is at risk each month from subscribers who are likely to churn?
6. How well does each monthly group of new subscribers stay over time, and where are active subscribers and monthly revenue heading?

## Decisions These Questions Support:

1. Decide which plans and subscriber groups to focus retention efforts on.
2. Decide whether discounts are bringing in lasting subscribers or just short-term ones who leave when the discount ends.
3. Decide which customers it is worth giving a retention offer to, and what pain point to address for them.
4. Decide whether or not to run a campaign that moves subscribers onto auto-renewal.
5. Decide how much retention budget is worth spending, based on the revenue it could save.
6. Decide whether retention is getting better or worse, and set targets for the coming months.

## Deliverables

Stakeholders will receive:
- A dashboard with the key retention KPIs, cohort retention and churn risk by segment
- A churn-risk score for every subscriber whose plan is about to expire, with the main reasons behind each score
- A short memo summarizing the findings and recommendations

## Scope and Limitations

- From data alone we are unable to pinpoint the exact reason for churn (there are no surveys or support tickets), but we can find behaviors and traits that are common among churners.
- The data covers 2015 to early 2017 for one company in one market, so the patterns may not hold today or for other businesses. To make sure the churn model holds up, it will be trained on earlier months and tested on a later month it has never seen.
- There is no data on marketing campaigns, competitor prices or app changes, so their effects can't be measured.

## Success Criteria

- Every business question above is answered with a number, a chart or a clear "the data can't tell us".
- The churn model ranks risky subscribers better than a simple rule (such as "not on auto-renew"), measured on a later month it was not trained on.
- The director can use the dashboard to pick which subscribers to target and explain why, without needing an analyst in the room.
- KPI definitions are written down and agreed on, so everyone calculates churn the same way.
