# Olist marketplace analysis

Analysis of 96,000 delivered orders from a Brazilian marketplace (January 2017 to August 2018). I wanted to know how much the marketplace can earn per order, whether buyers come back, and what late delivery does to reviews.

Stack: SQL (DuckDB), Python, pandas, statsmodels, matplotlib.

[Open the interactive dashboard](https://htmlpreview.github.io/?https://github.com/ArkadiyOs23/olist-marketplace-analytics/blob/main/docs/index.html): sales, late orders and reviews with filters by period and state.

[![Dashboard with sales, late orders and reviews](images/08_dashboard.png)](https://htmlpreview.github.io/?https://github.com/ArkadiyOs23/olist-marketplace-analytics/blob/main/docs/index.html)

## What I found

Buyers rarely come back. 3% of them placed a second order, or 4.6% among those with a full year of history. Acquisition has to pay off on the first order, which is about R$21 at a 15% commission. The dataset has no commission, so 15% is my assumption.

Late orders are 6.7% of reviewed orders but 32.6% of all 1 and 2 star reviews.

Part of that probably comes from survey timing. 64% of late orders were reviewed before the parcel arrived, and 82% of those scores were bad. When customers answered after delivery, 28% were bad. The gap holds for orders with a similar delay.

![Share of bad reviews by when the customer answered](images/05_review_timing.png)

Delays are concentrated. November 2017, February 2018 and March 2018 had 48% of late orders and 22% of all orders. In the state of Rio de Janeiro 12% of orders came late, in São Paulo 4.5%.

![Late orders by month](images/06_delay_months.png)

## What I would suggest

1. Send the review survey after the order is delivered. While it is late, send an update with a new date instead.
2. Recalculate promised dates for peak months and for states with frequent delays. I would A/B test this, because a longer promise can lower conversion.
3. Track how fast sellers hand parcels over. When they are late, 21% of orders miss the promised date, compared with 5% otherwise.

## How I checked it

- Share of bad reviews, late vs on time: two-proportion z-test, difference 53 pp, 95% CI from 52 to 54.
- Average score: 2.27 vs 4.29, bootstrap 95% CI of the difference from -2.06 to -1.98.
- For orders with the same state, month and similar delivery time, the gap is still about 40 pp.
- Buyers with a late first order returned less often (1.35% vs 1.83%), but the difference is not significant (p = 0.069), so I left it out of the findings.

## Limitations

- The data has no commission, marketing costs or visits, so I can't calculate profit or conversion.
- The link between delays and reviews is a correlation. Unhappy customers may also answer the survey faster.
- People who first bought in 2018 had less time to return, so the overall 3% is too low. That is why I also give the one-year figure.

## Files

```
notebooks/olist_analysis.ipynb   full analysis with charts
sql/                             queries, run 00_base.sql first
docs/index.html                  interactive dashboard, one HTML file
dashboard/                       aggregated CSV files behind the dashboard
images/                          charts
```

## How to run

```bash
pip install -r requirements.txt
jupyter notebook notebooks/olist_analysis.ipynb
```

The notebook downloads the data from the Olist repository. In Google Colab, run `!pip install duckdb` first.

## Data

[Olist repository](https://github.com/olist/work-at-olist-data), described on [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). License: CC BY-NC-SA 4.0. The raw tables are not included here.
