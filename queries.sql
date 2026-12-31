USE dunnhumby;

CREATE INDEX idx_household ON transaction_data (household_key);
CREATE INDEX idx_q3 ON transaction_data (household_key, basket_id, sales_value);

-- Q1: Weekly sales trend
SELECT week_no, ROUND(SUM(sales_value),2) AS total_sales,
       COUNT(DISTINCT basket_id) AS total_bills,
       COUNT(DISTINCT household_key) AS families_shopped
FROM transaction_data GROUP BY week_no ORDER BY week_no;

-- Q2: Top departments
SELECT p.department, ROUND(SUM(t.sales_value),2) AS total_sales
FROM transaction_data t JOIN product p ON t.product_id = p.product_id
GROUP BY p.department ORDER BY total_sales DESC LIMIT 10;

-- Q3: Top 10 households
SELECT household_key, ROUND(SUM(sales_value),2) AS total_spent,
       COUNT(DISTINCT basket_id) AS total_bills,
       ROUND(SUM(sales_value)/COUNT(DISTINCT basket_id),2) AS avg_bill
FROM transaction_data GROUP BY household_key
ORDER BY total_spent DESC LIMIT 10;

-- Q4: Shopping frequency groups
WITH family AS (
  SELECT household_key, COUNT(DISTINCT basket_id) AS bills, SUM(sales_value) AS spent
  FROM transaction_data GROUP BY household_key)
SELECT CASE WHEN bills >= 200 THEN 'Frequent'
            WHEN bills >= 50 THEN 'Regular' ELSE 'Occasional' END AS shopper_type,
       COUNT(*) AS families, ROUND(AVG(bills),1) AS avg_bills,
       ROUND(SUM(spent)/SUM(bills),2) AS avg_bill_value,
       ROUND(SUM(spent),2) AS total_sales
FROM family GROUP BY shopper_type ORDER BY total_sales DESC;

-- Q5: Slowing or stopped households
WITH last_day AS (SELECT MAX(day) AS d FROM transaction_data),
family AS (
  SELECT t.household_key,
         SUM(CASE WHEN t.day > l.d-84 THEN t.sales_value ELSE 0 END) AS recent,
         SUM(CASE WHEN t.day > l.d-168 AND t.day <= l.d-84
                  THEN t.sales_value ELSE 0 END) AS earlier
  FROM transaction_data t CROSS JOIN last_day l GROUP BY t.household_key)
SELECT CASE WHEN recent = 0 AND earlier = 0 THEN 'Inactive 24+ weeks'
            WHEN recent = 0 THEN 'Stopped'
            WHEN recent < earlier*0.5 THEN 'Slowing' ELSE 'Active' END AS status,
       COUNT(*) AS families, ROUND(SUM(earlier),2) AS earlier_sales,
       ROUND(SUM(recent),2) AS recent_sales
FROM family GROUP BY status ORDER BY families DESC;

-- Q6: Campaign coupon use
SELECT ct.campaign, COUNT(DISTINCT ct.household_key) AS families_sent,
       COUNT(DISTINCT cr.household_key) AS families_used,
       ROUND(100*COUNT(DISTINCT cr.household_key)/COUNT(DISTINCT ct.household_key),1) AS use_percent
FROM campaign_table ct
LEFT JOIN coupon_redempt cr ON cr.household_key = ct.household_key AND cr.campaign = ct.campaign
GROUP BY ct.campaign ORDER BY use_percent DESC;

-- Q7: Before vs during campaign (uses a small daily summary table)
DROP TABLE IF EXISTS daily_spend;
CREATE TABLE daily_spend AS
  SELECT household_key, day, SUM(sales_value) AS spent
  FROM transaction_data GROUP BY household_key, day;
CREATE INDEX idx_daily ON daily_spend (household_key, day, spent);

SELECT c.campaign,
       ROUND(SUM(CASE WHEN t.day < c.start_day THEN t.spent ELSE 0 END),2) AS before_sales,
       ROUND(SUM(CASE WHEN t.day >= c.start_day THEN t.spent ELSE 0 END),2) AS during_sales
FROM campaign_desc c
JOIN campaign_table ct ON ct.campaign = c.campaign
JOIN daily_spend t ON t.household_key = ct.household_key
 AND t.day BETWEEN c.start_day-(c.end_day-c.start_day+1) AND c.end_day
WHERE c.end_day <= (SELECT MAX(day) FROM daily_spend)
GROUP BY c.campaign ORDER BY c.campaign;

-- Q8: Spending by age group
SELECT d.age_desc, COUNT(*) AS families, ROUND(AVG(f.spent),2) AS avg_spent,
       ROUND(AVG(f.bills),1) AS avg_bills
FROM hh_demographic d
JOIN (SELECT household_key, SUM(sales_value) AS spent,
             COUNT(DISTINCT basket_id) AS bills
      FROM transaction_data GROUP BY household_key) f
  ON f.household_key = d.household_key
GROUP BY d.age_desc ORDER BY d.age_desc;
