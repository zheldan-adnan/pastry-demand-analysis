-- 01 Raw totals ("truth numbers")
-- Pieces sold and days with sales per pastry, straight from the sales lines.
-- Used later to check that the cleaned views lose nothing.

SELECT
  article_no,
  MAX(item_name) AS item_name,
  SUM(qty) AS total_pcs,
  COUNT(DISTINCT sales_date) AS days_with_sales
FROM `prelude-dw.prelude.fact_sales_line`
WHERE line_type = 'item'                      -- real sales only (no discount / void lines)
  AND article_no IN (407, 408, 409, 410)      -- the 4 pastries
GROUP BY article_no
ORDER BY article_no;
