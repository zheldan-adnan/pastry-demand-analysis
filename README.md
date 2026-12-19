# Pastry Demand Analysis: Ordering Smarter to Cut Waste

**Prelude Uluwatu · Feb–Nov 2026 · SQL (BigQuery) · Data Studio**

## Summary
A cafe was throwing away pastry often: the supplier's minimum order (5 pieces, 6 for banana danish) was more than 2 days of sales, and pastry lasts 2 days. I analysed 10 months of POS data and found that **87% of pastry sales happen on weekdays** and **plain croissant sells on only 47% of open days**. The cafe now orders by "cover period" instead of a fixed schedule, and is testing frozen plain croissant baked each morning.

📊 [Live dashboard](https://datastudio.google.com/reporting/631cacec-dd9c-4621-b454-698e4844dfd7)

![Weekly pastry sales](images/weekly_trend.png)

## The problem
- 4 pastries: plain croissant, almond croissant, pain au chocolat, banana choco danish
- Minimum order: 5 pieces per variant (banana choco danish: 6)
- Shelf life: 2 days
- Orders on Monday, Wednesday and Friday, delivered the next morning

**Question:** how many of each pastry really sell per day, per week, and on weekdays against weekends, so we can order with less waste?

## Data and tools
| Part | Detail |
|---|---|
| Source | POS sales export, Feb–Nov 2026 (83,442 sales lines, 302 open days) |
| Storage | Small data warehouse in Google Sheets (fact and dimension tables) |
| Analysis | BigQuery SQL: CTEs, CROSS JOIN, LEFT JOIN, COALESCE, views |
| Dashboard | Data Studio |

## Method
**The hard part:** in the raw data, a day when nobody bought a pastry has **no row at all**, so a simple average skips it and shows demand as too high. For plain croissant, the weekly average came out as 4.7 instead of the true 4.1.

1. **Truth numbers.** Summed pieces sold per pastry from the raw sales lines, to check against later. ([01](sql/01_raw_totals.sql))
2. **Daily view with zeros.** Paired every open day with every pastry (CROSS JOIN), added the sales (LEFT JOIN) and wrote 0 where nothing sold (COALESCE). ([02](sql/02_v_pastry_daily.sql))
3. **Check.** The view matched the raw data exactly: the same totals (238 / 423 / 400 / 465 pieces) and the same days with sales. ([03](sql/03_check_daily_view.sql))
4. **Weekly view.** Pieces per week, split into weekdays and weekends. ([04](sql/04_v_pastry_weekly.sql))
5. **Label fix.** One pastry had a second name with a stray `*` from discount lines; the name lookup now uses real sales lines only.
6. **Speed.** Saved the views as tables for a fast dashboard, refreshed monthly with one query. ([07](sql/07_refresh_tables.sql))

## Findings (last 8 weeks, 12 Oct – 29 Nov 2026)
| Pastry | Per week (pcs) | Weekdays | Weekend | Share of sales | Open days with a sale* |
|---|---|---|---|---|---|
| Pain au chocolat | 10.1 | 8.8 | 1.4 | 32% | 65% |
| Almond croissant | 8.9 | 7.8 | 1.1 | 28% | 65% |
| Banana choco danish | 8.6 | 7.6 | 1.0 | 27% | 66% |
| Plain croissant | 4.1 | 3.4 | 0.8 | 13% | 47% |

\* Feb–Nov 2026. Queries: [05](sql/05_last_8_weeks_summary.sql)

- **Weekdays carry the sales.** 87% of pieces sell Monday to Friday (220 against 34). Per day, a weekday sells about 2.6 times a weekend day.
- **Demand is falling.** The last 8 weeks are about 15% below the Feb–Nov weekly average, with the low season (December) ahead.
- **The leader changed.** Banana choco danish sold most until about May; pain au chocolat leads now; almond croissant stays second.
- **Plain croissant is the waste problem.** It sells about 4 a week, so one minimum order of 5 is more than a week of sales for a pastry that lasts 2 days.

![Weekday vs weekend](images/weekday_vs_weekend.png)

## Decision
Each delivery covers the days until the next one. On each order day, the team counts the stock and orders the minimum only if it is below the need for the next period (8-week average, rounded up). ([06](sql/06_need_per_cover_period.sql))

| Order day | Covers | Plain | Almond | Pain au chocolat | Banana |
|---|---|---|---|---|---|
| Monday | Tue–Wed | 2 | 4 | 4 | 4 |
| Wednesday | Thu–Fri | 2 | 3 | 4 | 3 |
| Friday | Sat–Mon | 2 | 3 | 3 | 2 |

- **Almond, pain au chocolat, banana:** order by the table; Friday's order is the smallest, because Saturday to Monday is the slowest period.
- **Plain croissant:** test frozen croissants, baked about 1 each morning, because demand is too low and irregular for a minimum of 5 fresh pieces.

## Result (coming: early 2027)
A 3–4 week test comparing fresh against frozen plain croissant on: wasted pieces per week, cost per sold piece, days sold out, and a team taste score.

## What I'd do next
- Check the weeks when all four pastries dipped together against total cafe bills and holidays
- Add a rolling "last 8 weeks" date filter to the dashboard
- Extend the date table into 2027

---
*Shared with permission from the cafe's management. Piece counts only; no prices or guest data.*
