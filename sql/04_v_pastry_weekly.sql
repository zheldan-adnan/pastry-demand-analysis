-- 04 Weekly view, built on the daily view (so empty weeks count as 0)
-- open_days below 6 = partial week (start/end of the data), filtered in the dashboard.

CREATE OR REPLACE VIEW `prelude-dw.prelude.v_pastry_weekly` AS
SELECT
  week_num,
  MIN(sales_date) AS week_start,
  article_no,
  MAX(item_name) AS item_name,
  COUNT(*) AS open_days,
  SUM(pcs) AS pcs_week,
  SUM(CASE WHEN NOT is_weekend THEN pcs ELSE 0 END) AS pcs_weekday,
  SUM(CASE WHEN is_weekend THEN pcs ELSE 0 END) AS pcs_weekend
FROM `prelude-dw.prelude.v_pastry_daily`
GROUP BY week_num, article_no;
