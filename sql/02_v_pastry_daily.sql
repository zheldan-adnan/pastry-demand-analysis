-- 02 Daily view: every open day x every pastry, with 0 on days with no sales
-- Why: in the raw data a day with no sales has no row, so simple averages
-- skip it and show demand as too high (plain croissant: 4.7/week instead of 4.1).

CREATE OR REPLACE VIEW `prelude-dw.prelude.v_pastry_daily` AS
WITH dates AS (                         -- every open day in the period
  SELECT date, weekday_name, weekday_num, is_weekend, week_num, month_name
  FROM `prelude-dw.prelude.dim_date`
  WHERE is_open = TRUE
    AND date BETWEEN '2026-02-01'
             AND (SELECT MAX(sales_date) FROM `prelude-dw.prelude.fact_sales_line`)
),
items AS (                              -- the 4 pastries, one name each
  SELECT article_no, MAX(item_name) AS item_name
  FROM `prelude-dw.prelude.fact_sales_line`
  WHERE line_type = 'item'              -- avoids odd names from discount lines
    AND article_no IN (407, 408, 409, 410)
  GROUP BY article_no
),
sales AS (                              -- pieces sold per day per pastry
  SELECT sales_date, article_no, SUM(qty) AS pcs
  FROM `prelude-dw.prelude.fact_sales_line`
  WHERE line_type = 'item'
    AND article_no IN (407, 408, 409, 410)
  GROUP BY sales_date, article_no
)
SELECT
  d.date AS sales_date,
  i.article_no,
  i.item_name,
  d.weekday_name,
  d.weekday_num,
  d.is_weekend,
  d.week_num,
  d.month_name,
  CASE                                   -- which delivery covers this day
    WHEN d.weekday_name IN ('Tue', 'Wed') THEN '1 Tue-Wed'
    WHEN d.weekday_name IN ('Thu', 'Fri') THEN '2 Thu-Fri'
    ELSE '3 Sat-Mon'
  END AS cover_period,
  COALESCE(s.pcs, 0) AS pcs              -- 0 when nothing sold
FROM dates AS d
CROSS JOIN items AS i                    -- every day x every pastry
LEFT JOIN sales AS s                     -- keep days with no sales
  ON s.sales_date = d.date
 AND s.article_no = i.article_no;
