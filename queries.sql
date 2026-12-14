-- Q1. Who are the top 10 customers by spend?
SELECT customer_id, SUM(amount) AS spend, RANK() OVER (ORDER BY SUM(amount) DESC) AS rnk
FROM orders GROUP BY customer_id ORDER BY rnk LIMIT 10;

-- Q2. Who are the top 2 customers in each city?
WITH s AS (SELECT c.city, c.name, SUM(o.amount) AS spend FROM orders o JOIN customers c USING(customer_id) GROUP BY c.customer_id),
r AS (SELECT *, DENSE_RANK() OVER (PARTITION BY city ORDER BY spend DESC) AS rnk FROM s)
SELECT * FROM r WHERE rnk <= 2 ORDER BY city, rnk;

-- Q3. What is the running total of monthly sales?
WITH m AS (SELECT substr(order_date,1,7) AS month, SUM(amount) AS sales FROM orders GROUP BY month)
SELECT month, sales, SUM(sales) OVER (ORDER BY month) AS running_total FROM m;

-- Q4. How much did sales grow month on month?
WITH m AS (SELECT substr(order_date,1,7) AS month, SUM(amount) AS sales FROM orders GROUP BY month)
SELECT month, sales, ROUND(100.0*(sales - LAG(sales) OVER (ORDER BY month)) / LAG(sales) OVER (ORDER BY month), 1) AS growth_pct FROM m;

-- Q5. What is the 3-month moving average of sales?
WITH m AS (SELECT substr(order_date,1,7) AS month, SUM(amount) AS sales FROM orders GROUP BY month)
SELECT month, sales, ROUND(AVG(sales) OVER (ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)) AS moving_avg FROM m;

-- Q6. What share of sales does each category give?
SELECT category, SUM(amount) AS sales, ROUND(100.0*SUM(amount)/SUM(SUM(amount)) OVER (), 1) AS pct
FROM orders GROUP BY category ORDER BY sales DESC;

-- Q7. How many customers are High, Medium and Low value?
WITH s AS (SELECT customer_id, SUM(amount) AS spend FROM orders GROUP BY customer_id)
SELECT CASE WHEN spend >= 150000 THEN 'High' WHEN spend >= 60000 THEN 'Medium' ELSE 'Low' END AS segment,
COUNT(*) AS customers, SUM(spend) AS sales FROM s GROUP BY segment ORDER BY sales DESC;

-- Q8. What is the average gap in days between a customer's orders?
WITH g AS (SELECT julianday(order_date) - julianday(LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date)) AS gap FROM orders)
SELECT ROUND(AVG(gap), 1) AS avg_gap_days FROM g;

-- Q9. Cohorts: how many customers from each first-order month return in later months?
WITH f AS (SELECT customer_id, MIN(CAST(substr(order_date,6,2) AS INT)) AS cohort FROM orders GROUP BY customer_id),
a AS (SELECT DISTINCT f.cohort, o.customer_id, CAST(substr(o.order_date,6,2) AS INT) - f.cohort AS month_no FROM orders o JOIN f USING(customer_id))
SELECT cohort, month_no, COUNT(*) AS active,
ROUND(100.0*COUNT(*) / FIRST_VALUE(COUNT(*)) OVER (PARTITION BY cohort ORDER BY month_no), 1) AS retention_pct
FROM a GROUP BY cohort, month_no ORDER BY cohort, month_no;

-- Q10. What percentage of each month's customers return the next month?
WITH a AS (SELECT DISTINCT customer_id, CAST(substr(order_date,6,2) AS INT) AS m FROM orders)
SELECT a.m AS month, COUNT(*) AS customers, COUNT(b.customer_id) AS returned,
ROUND(100.0*COUNT(b.customer_id)/COUNT(*), 1) AS retention_pct
FROM a LEFT JOIN a AS b ON a.customer_id = b.customer_id AND b.m = a.m + 1
WHERE a.m < 12 GROUP BY a.m;
