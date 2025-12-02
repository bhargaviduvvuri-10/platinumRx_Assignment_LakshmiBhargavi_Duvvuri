-- Q1: For every user, get user_id and last booked room_no
SELECT b.user_id, b.room_no, b.booking_date AS last_booking_date
FROM bookings b
JOIN (
  SELECT user_id, MAX(booking_date) AS last_booking_date
  FROM bookings
  GROUP BY user_id
) lastb
  ON b.user_id = lastb.user_id
 AND b.booking_date = lastb.last_booking_date;

-- Q2: booking_id and total billing amount of every booking created in November 2021
SELECT b.booking_id,
       SUM(COALESCE(bc.item_quantity,0) * COALESCE(it.item_rate,0)) AS total_amount
FROM bookings b
JOIN booking_commercials bc ON bc.booking_id = b.booking_id
LEFT JOIN items it ON it.item_id = bc.item_id
WHERE b.booking_date >= '2021-11-01' AND b.booking_date < '2021-12-01'
GROUP BY b.booking_id;

-- Q3: bill_id and bill amount of all bills raised in October 2021 having bill amount > 1000
SELECT bc.bill_id,
       SUM(COALESCE(bc.item_quantity,0) * COALESCE(it.item_rate,0)) AS bill_amount
FROM booking_commercials bc
LEFT JOIN items it ON it.item_id = bc.item_id
WHERE bc.bill_date >= '2021-10-01' AND bc.bill_date < '2021-11-01'
GROUP BY bc.bill_id
HAVING SUM(COALESCE(bc.item_quantity,0) * COALESCE(it.item_rate,0)) > 1000;

-- Q4: most ordered and least ordered item of each month of year 2021
WITH qty_per_month AS (
  SELECT DATE_TRUNC('month', bc.bill_date) AS month_start,
         bc.item_id,
         it.item_name,
         SUM(COALESCE(bc.item_quantity,0)) AS total_qty
  FROM booking_commercials bc
  LEFT JOIN items it ON it.item_id = bc.item_id
  WHERE bc.bill_date >= '2021-01-01' AND bc.bill_date < '2022-01-01'
  GROUP BY 1, bc.item_id, it.item_name
),
ranked AS (
  SELECT *,
         ROW_NUMBER() OVER (PARTITION BY month_start ORDER BY total_qty DESC) AS rn_desc,
         ROW_NUMBER() OVER (PARTITION BY month_start ORDER BY total_qty ASC)  AS rn_asc
  FROM qty_per_month
)
SELECT month_start, item_id, item_name, total_qty, 'MOST' AS type
FROM ranked WHERE rn_desc = 1
UNION ALL
SELECT month_start, item_id, item_name, total_qty, 'LEAST' AS type
FROM ranked WHERE rn_asc = 1
ORDER BY month_start, type;

-- Q5: customers with the second highest bill value of each month of year 2021
WITH bill_totals AS (
  SELECT bc.bill_id, b.user_id, DATE_TRUNC('month', bc.bill_date) AS month_start,
         SUM(COALESCE(bc.item_quantity,0) * COALESCE(it.item_rate,0)) AS bill_amount
  FROM booking_commercials bc
  JOIN bookings b ON b.booking_id = bc.booking_id
  LEFT JOIN items it ON it.item_id = bc.item_id
  WHERE bc.bill_date >= '2021-01-01' AND bc.bill_date < '2022-01-01'
  GROUP BY bc.bill_id, b.user_id, month_start
), ranked AS (
  SELECT bt.*, ROW_NUMBER() OVER (PARTITION BY month_start ORDER BY bill_amount DESC) AS rn
  FROM bill_totals bt
)
SELECT month_start, bill_id, user_id, bill_amount
FROM ranked
WHERE rn = 2
ORDER BY month_start;
