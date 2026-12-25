# Marketing A/B Test: Did the Advertisement Increase Sales?

**Business question:** Did showing ads increase purchases compared with a control group, by how much, and is the campaign worth its cost?
**Data:** Kaggle "Marketing A/B Testing" dataset, 588,101 users. Ad group: 564,577 users (96%). PSA control group (saw a harmless public service announcement): 23,524 users (4%).
**Tools:** Python (pandas, statsmodels, matplotlib, seaborn), SQL Server (T-SQL), Power BI.

## Headline result

| Group | Users | Conversions | Conversion rate |
|---|---|---|---|
| Ad | 564,577 | 14,423 | 2.555% |
| PSA (control) | 23,524 | 420 | 1.785% |

**Lift: +0.77 percentage points (95% CI +0.60 to +0.94), +43% relative, p < 0.001.** About 8 extra buyers for every 1,000 users who see the ads.

## Key findings
1. **The ads work.** Conversion rose from 1.785% to 2.555%, and even the low end of the confidence interval is clearly positive.
2. **They work on every day and time band.** Lift is positive on all 7 days and in all 4 time bands (Thursday and Sunday are not clearly different from zero). Each day has only about 2,900 to 3,900 PSA users, so day-by-day differences are noisy and should not be over-read.
3. **Repeated exposure seems to matter (exploratory).** Users who saw 1-20 ads (66% of the ad group) show no lift (-0.02 pp), yet they received 21% of all impressions. Lift starts at 21-50 ads (+0.74 pp) and is largest at 51-100 ads (+5.86 pp, 0.84 extra conversions per 1,000 ads).
4. **Impressions are very uneven:** the top 10% of users receive 47.1% of all ad impressions.
5. **Break-even value per conversion is about $16** (assumes CPM $5 and free PSA impressions). For 100,000 users: a $10 conversion loses money (ROI -38%), $25 gives ROI +55%, $50 gives +210%.

## Recommendations
1. Keep the campaign **if one extra purchase is worth more than about $16** in profit; check this with the real CPM and margin.
2. Avoid making budget decisions based only on day or hour differences, as some segment results are statistically uncertain.3. Run a **frequency test** (for example, move spend from users who see few ads towards the 51-100 ad range) before changing the budget.
4. Check whether very heavy exposure (100+ ads) is still efficient.
5. In the next experiment, use a larger control group (e.g. 50/50), record user history before the test, and log real ad cost and revenue per purchase.

## What is in this project
| Part | What it does | File |
|---|---|---|
| **Python** | Full analysis: data checks, lift, confidence interval, z-test, day/hour/exposure segments, ROI | `notebooks/ab-test-marketing.ipynb` |
| **SQL Server** | 9 queries that reproduce the key numbers (data checks, conversion rates, lift, day/hour/ad bands, top 10% share, break-even) | `sql/Market.sql` |
| **Power BI** | 2-page dashboard for business users | `dashboard/Marketing_AB.pbix` |

The SQL results match the notebook (for example 2.555% vs 1.785%, lift 0.769 pp, top 10% share 47.1%, break-even $16.13).

## SQL queries (`sql/Market.sql`)
1. Row count, missing values, duplicate user IDs
2. Users and share per test group
3. Conversions and conversion rate per group
4. Lift (percentage points) and relative lift
5. Ad rate, PSA rate and lift for each day of the week
6. Lift by time band (Night, Morning, Afternoon, Evening)
7. Ad bands (1-20, 21-50, 51-100, 101+): rates, lift and impression share
8. Share of ad impressions received by the top 10% of users (`NTILE`)
9. Break-even value per conversion with a variable CPM

## Power BI dashboard
**Page 1: Marketing Overview** shows the key numbers (users, conversions, ad rate, PSA rate, lift, relative lift), conversion rate of Ad vs PSA, and how many users fall into each ad-exposure band.
![Marketing Overview](dashboard/marketing_overview.png)

**Page 2: Campaign Analysis** shows the overall conversion rate by day, hour band and ads band, plus the size of each test group.
![Campaign Analysis](dashboard/campaign_analysis.png)

*Note: Page 2 shows the conversion rate of all users in each segment (ad and PSA combined). The ad-vs-PSA lift for each segment is in SQL queries 5-7 and in the notebook.*

## Charts from the notebook
![Conversion](images/01_conversion.png)
![Day and hour](images/02_day_hour.png)
![Exposure](images/03_exposure.png)

## How I did it
1. **Checked the data:** no missing values, no duplicates, one row per user.
2. **Compared conversion rates** of the two groups: absolute and relative lift, 95% confidence interval and a z-test.
3. **Checked consistency** across days of the week and time-of-day bands.
4. **Explored ad exposure** by grouping users into 1-20, 21-50, 51-100 and 101+ ads.
5. **Estimated ROI** with clearly stated assumptions (CPM $5, PSA impressions free) and found the break-even value per conversion.
6. **Rebuilt the key metrics in SQL** and **visualised them in Power BI.**

## Limitations
- Ad exposure and day/hour are measured during the campaign, not before it. Heavy-exposure users may simply be more active buyers (PSA conversion also rises from 0.51% to 11.88% with exposure), so finding 3 is a pattern, not proof of cause.
- No pre-experiment user data, so randomisation cannot be fully checked; the 96/4 split is unusual.
- The PSA group is small, so segment results have wide intervals and are directional only.
- ROI depends on assumed cost and conversion value; no real cost or revenue data was available.

## Project structure
```
notebooks/   ab-test-marketing.ipynb   (Python analysis, charts, findings)
sql/         Market.sql                (9 SQL Server queries)
dashboard/   Marketing_AB.pbix, marketing_overview.png, campaign_analysis.png
images/      charts from the notebook
data/        place marketing_AB.csv here (not committed, see data/README.md)
```
**To run the notebook:** `pip install -r requirements.txt`, put `marketing_AB.csv` in `data/`, open the notebook and "Run All".
**SQL:** import `marketing_AB.csv` into a SQL Server table named `marketing_AB` (drop the extra index column), then run `sql/Market.sql`.
**Dashboard:** open `Marketing_AB.pbix` in Power BI Desktop.
