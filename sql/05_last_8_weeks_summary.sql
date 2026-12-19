-- 05 Last 8 weeks summary (weeks 41-48, 12 Oct - 29 Nov 2026)
-- Result: pain au choco 10.1/week, almond 8.9, banana 8.6, plain croissant 4.1.

SELECT
  article_no,
  MAX(item_name) AS item_name,
  COUNT(*) AS weeks_counted,
  ROUND(AVG(pcs_week), 1) AS avg_per_week,
  ROUND(AVG(pcs_weekday), 1) AS weekday_avg_per_week,
  ROUND(AVG(pcs_weekend), 1) AS weekend_avg_per_week,
  MIN(pcs_week) AS min_week,
  MAX(pcs_week) AS max_week
FROM `prelude-dw.prelude.v_pastry_weekly`
WHERE week_num BETWEEN 41 AND 48
GROUP BY article_no
ORDER BY article_no;
