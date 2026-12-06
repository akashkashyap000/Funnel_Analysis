# Olist E-Commerce Funnel Analysis

An analysis of 99,441 orders from the Olist Brazilian marketplace. It looks at where orders fall out of the fulfillment funnel, how much revenue that costs, and how late delivery affects customer reviews.

**Tools:** PostgreSQL (pgAdmin4), Python (pandas, Seaborn, Matplotlib), Power BI

![Dashboard](Dashboard.png)

## Business question

An online marketplace only earns revenue on an order that reaches the customer, and a late order often comes back as a bad review. The questions here were:

- Where in the fulfillment funnel are orders lost, and what is that worth?
- How many orders arrive late?
- How much does late delivery hurt customer satisfaction?

## Dataset

- Source: [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle
- 99,441 orders across 5 related tables
- Period: 2016 to 2018

## Key findings

- The business generated **R$16.0 million** in revenue (R$16,008,872) with an average order value of **R$160.99** and an average review score of **4.09**.
- About 97% of orders were delivered (96.48K). The roughly 3,000 that were not sit mostly in three statuses: still marked "shipped" (about 1,100), cancelled (about 630) and unavailable (about 610).
- Cancelled and unavailable orders account for **R$269,735** in order value.
- **7,826 delivered orders arrived late, which is 8.11%** of delivered orders.
- Late delivery has a large effect on reviews. Late orders average **2.57 stars against 4.29** for on-time orders, a score about 40% lower.
- There are **11,424 one-star reviews**.
- Revenue is concentrated in one payment type, which brings in 78.3% of the total (R$12.54M).

## Approach

1. **SQL.** Joined the 5 related tables in PostgreSQL and calculated order status counts, delivery performance, revenue and review scores.
2. **Exploratory analysis.** Used pandas, Seaborn and Matplotlib to check distributions and the relationship between delivery time and review score.
3. **Dashboard.** Built a Power BI report with headline KPIs, the order fulfillment funnel, revenue by payment type, delivery performance and the review score distribution.

## Recommendations

1. Audit carrier performance and fix last-mile delivery, since lateness is what pulls review scores down.
2. Set delivery SLAs with logistics partners and track them against the carrier.
3. Tell customers early when an order is going to be late, and offer a voucher to those affected.
4. Follow up with customers whose orders were cancelled or unavailable with a recovery offer.

## Limitations

- This is a public dataset from 2016 to 2018, so the rates may not describe the platform today.
- The analysis shows that late delivery goes with lower review scores. It does not prove that lateness alone caused them.
- R$269,735 is order value, not profit.

## Repository structure

<!-- Paste your file list here, for example:
```
SQL queries
Python notebook
Power BI file (.pbix)
Dashboard.png
```
-->

## Author

Akash Kashyap
[GitHub](https://github.com/akashkashyap000)
