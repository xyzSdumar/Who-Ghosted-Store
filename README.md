# Retail Customer and Campaign Analytics

SQL analysis of the dunnhumby grocery dataset (about 26 lakh sales rows, 2,500 households, 102 weeks).

**Tools:** MySQL, MySQL Workbench. Power BI dashboard: planned.

## Business questions and findings

| # | Question | Status / finding |
|---|---|---|
| 1 | Weekly sales trend | 102 weeks returned. Weeks 1–6 rise as more households appear, so this is not treated as business growth. |
| 2 | Top departments | GROCERY (40.9 lakh) is about 4 times DRUG GM (10.6 lakh). |
| 3 | Top households | Highest spender: household 1023 (38,320 over 603 bills). |
| 4 | Shopping frequency | 14% of households (200+ bills) bring 35% of sales. |
| 5 | Slowing or stopped | 282 households slowing (their 12-week sales fell from 105,774 to 31,003); 115 stopped. |
| 6 | Coupon use by campaign | Highest visible: campaign 18 (18.9%), campaign 13 (18.2%). |
| 7 | Before vs during campaign | 29 campaigns returned. Campaigns 1–6 changed between -2.3% and +16.4%, so results are mixed in this sample. |
| 8 | Age group differences | 35-44 has the highest average spend (6,403); 65+ the lowest (4,241). |

## Recommendations to test
- Protect the frequent shoppers, who bring 35% of sales.
- Send win-back offers to slowing households first.
- Measure future campaigns against a similar group that did not receive them.

## Tables
transaction_data, product, hh_demographic, campaign_desc, campaign_table, coupon, coupon_redempt

## Performance
Added indexes on transaction_data, including a covering index on (household_key, basket_id, sales_value).

The campaign query was stopped after 306 seconds on the raw table. With a daily summary table (225,533 rows) and an index, it ran in 1.9 seconds, excluding the one-time setup.

## Definitions (my own choices)
- Frequent: 200+ bills. Regular: 50–199. Occasional: under 50.
- Slowing: last 84 days' spend is below half of the previous 84 days.
- Stopped: spend in the previous 84 days, none in the last 84.

## Limitations
- Demographics exist for only 801 households.
- `day` and `week_no` are relative numbers, not calendar dates.
- Campaigns with very few households (campaign 3 has 12) give unreliable percentages.
- Before/during comparisons do not prove that a campaign caused a change.

## How to run
1. Get the dunnhumby "The Complete Journey" dataset.
2. Load the CSVs into a MySQL database named `dunnhumby`.
3. Run `queries.sql` one query at a time.

**Author:** Syed Umar
