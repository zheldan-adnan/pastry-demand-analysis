-- 07 Monthly refresh: save the views as tables so the dashboard loads fast
-- Run after loading a new month of sales data.

CREATE OR REPLACE TABLE `prelude-dw.prelude.t_pastry_daily` AS
SELECT * FROM `prelude-dw.prelude.v_pastry_daily`;

CREATE OR REPLACE TABLE `prelude-dw.prelude.t_pastry_weekly` AS
SELECT * FROM `prelude-dw.prelude.v_pastry_weekly`;
