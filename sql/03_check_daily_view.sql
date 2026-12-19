-- 03 Check the daily view against the raw totals (01)
-- Must be true: total_pcs = raw total, and open_days - zero_days = days_with_sales.
-- Result: 238 / 423 / 400 / 465 pieces, 302 open days -> all matched.

SELECT
  article_no,
  MAX(item_name) AS item_name,
  COUNT(*) AS open_days,
  COUNTIF(pcs = 0) AS zero_days,
  SUM(pcs) AS total_pcs
FROM `prelude-dw.prelude.v_pastry_daily`
GROUP BY article_no
ORDER BY article_no;
