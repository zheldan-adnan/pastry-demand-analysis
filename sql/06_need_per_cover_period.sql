-- 06 Average need per delivery period (last 8 weeks)
-- Each delivery covers the days until the next one:
-- Mon order -> Tue-Wed, Wed order -> Thu-Fri, Fri order -> Sat-Mon.
-- Dividing a SUM by 8 weeks counts days with no sales as 0.

SELECT
  article_no,
  MAX(item_name) AS item_name,
  cover_period,
  SUM(pcs) AS pcs_8_weeks,
  ROUND(SUM(pcs) / 8, 1) AS avg_per_period,
  CAST(CEIL(SUM(pcs) / 8) AS INT64) AS need_rounded_up
FROM `prelude-dw.prelude.v_pastry_daily`
WHERE week_num BETWEEN 41 AND 48
GROUP BY article_no, cover_period
ORDER BY article_no, cover_period;
