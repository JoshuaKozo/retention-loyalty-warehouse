# User Stories

User stories for the retention dashboard. Each one links to a business question in the [business brief](business_brief.md) (Q1-Q6) and lists acceptance criteria, which are the checks that tell us the story is done.

## Director of Customer Retention

**1.** As a director of customer retention, I want to see the churn rate each month broken down by plan length and auto-renew, so that I can decide which plans and subscriber groups to focus the retention budget on. (Q1)

Acceptance criteria:
- Churn rate uses the definition in the KPI dictionary (no renewal within 30 days of a plan expiring)
- I can filter by month, plan length and auto-renew
- The latest month is compared with the month before

**2.** As a director of customer retention, I want to see how much monthly revenue is at risk from subscribers likely to churn, so that I can decide how much retention budget is worth spending. (Q5)

Acceptance criteria:
- Revenue at risk is shown for the upcoming month, split by churn-risk group (high, medium, low)
- The number of subscribers in each group is shown next to the revenue

## Finance Analyst

**3.** As a finance analyst, I want to see Monthly Recurring Revenue (MRR) and active subscribers over time, along with how each monthly group of new subscribers stays over time, so that I can update the revenue plan and give leadership a more informed picture of subscription performance. (Q6)

Acceptance criteria:
- MRR and active subscribers are shown as monthly line charts, using the KPI dictionary definitions
- A cohort retention table shows the share of each starting month's subscribers still active 1, 2, 3... months later
- Stretch: a 3-month forecast shown as a range, not a single number

## Retention Campaign Manager

**4.** As a retention campaign manager, I want a list of subscribers whose plans expire soon, ranked by churn risk with the main reasons behind each score, so that I can choose who gets a retention offer and tailor the message to them. (Q3)

Acceptance criteria:
- The list shows subscriber ID, plan expiration date, churn-risk score and the top reasons for that score
- It can be filtered by expiration week and risk level
- It can be exported for the campaign tool

**5.** As a retention campaign manager, I want to see which subscribers are not on auto-renew and how their churn rate compares with auto-renew subscribers, so that I can decide whether to run a campaign that moves them onto auto-renewal. (Q4)

Acceptance criteria:
- Shows the share of subscribers not on auto-renew each month and whether it is going up or down
- Shows churn rate for auto-renew vs not, side by side

## Pricing Manager

**6.** As a pricing manager, I want to compare how often subscribers who paid a discounted price churn versus those who paid full price, so that I can decide whether discounts bring in lasting subscribers or short-term ones. (Q2)

Acceptance criteria:
- A discount is defined as amount paid below list price, as in the KPI dictionary
- Churn rate is shown for discounted vs full price, and by plan length
- It also shows whether discounted subscribers renew at full price afterwards

## Regional Manager

**7.** As a regional manager, I want to see the same retention KPIs for only the cities in my region, so that I can track my region's performance without seeing other regions' data. (Q1)

Acceptance criteria:
- When I log in, every page is automatically filtered to my region's cities
- I cannot remove that filter or see other regions' numbers
