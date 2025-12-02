-- B1: Find the revenue we got from each sales channel in a given year
SELECT sales_channel, SUM(amount) AS revenue
FROM clinic_sales
WHERE datetime >= '2021-01-01' AND datetime < '2022-01-01'
GROUP BY sales_channel ORDER BY revenue DESC;

-- B2: Find top 10 most valuable customers for a given year
SELECT cs.uid, cu.name, SUM(cs.amount) AS total_spend
FROM clinic_sales cs
LEFT JOIN customer cu ON cu.uid = cs.uid
WHERE cs.datetime >= '2021-01-01' AND cs.datetime < '2022-01-01'
GROUP BY cs.uid, cu.name
ORDER BY total_spend DESC
LIMIT 10;

-- B3: Month-wise revenue, expense, profit, status (profitable / not-profitable) for a given year
WITH rev AS (
  SELECT DATE_TRUNC('month', datetime) AS month_start, SUM(amount) AS revenue
  FROM clinic_sales
  WHERE datetime >= '2021-01-01' AND datetime < '2022-01-01'
  GROUP BY 1
), exp AS (
  SELECT DATE_TRUNC('month', datetime) AS month_start, SUM(amount) AS expense
  FROM expenses
  WHERE datetime >= '2021-01-01' AND datetime < '2022-01-01'
  GROUP BY 1
)
SELECT COALESCE(r.month_start, e.month_start) AS month_start,
       COALESCE(r.revenue,0) AS revenue,
       COALESCE(e.expense,0) AS expense,
       COALESCE(r.revenue,0) - COALESCE(e.expense,0) AS profit,
       CASE WHEN COALESCE(r.revenue,0) - COALESCE(e.expense,0) > 0 THEN 'profitable' ELSE 'not-profitable' END AS status
FROM rev r
FULL OUTER JOIN exp e ON r.month_start = e.month_start
ORDER BY month_start;

-- B4: For each city find the most profitable clinic for a given month
WITH sales_month AS (
  SELECT cid, SUM(amount) AS revenue
  FROM clinic_sales
  WHERE datetime >= '2021-09-01' AND datetime < '2021-10-01'
  GROUP BY cid
), exp_month AS (
  SELECT cid, SUM(amount) AS expense
  FROM expenses
  WHERE datetime >= '2021-09-01' AND datetime < '2021-10-01'
  GROUP BY cid
), profit AS (
  SELECT c.cid, c.clinic_name, c.city, COALESCE(s.revenue,0) - COALESCE(e.expense,0) AS profit
  FROM clinics c
  LEFT JOIN sales_month s ON s.cid = c.cid
  LEFT JOIN exp_month e ON e.cid = c.cid
)
SELECT city, cid, clinic_name, profit
FROM (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY city ORDER BY profit DESC) AS rn FROM profit
) t
WHERE rn = 1
ORDER BY city;

-- B5: For each state find the second least profitable clinic for a given month
WITH sales_month AS (
  SELECT cid, SUM(amount) AS revenue
  FROM clinic_sales
  WHERE datetime >= '2021-09-01' AND datetime < '2021-10-01'
  GROUP BY cid
), exp_month AS (
  SELECT cid, SUM(amount) AS expense
  FROM expenses
  WHERE datetime >= '2021-09-01' AND datetime < '2021-10-01'
  GROUP BY cid
), profit AS (
  SELECT c.cid, c.clinic_name, c.state, COALESCE(s.revenue,0) - COALESCE(e.expense,0) AS profit
  FROM clinics c
  LEFT JOIN sales_month s ON s.cid = c.cid
  LEFT JOIN exp_month e ON e.cid = c.cid
)
SELECT state, cid, clinic_name, profit
FROM (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY state ORDER BY profit ASC) AS rn FROM profit
) t
WHERE rn = 2
ORDER BY state;
