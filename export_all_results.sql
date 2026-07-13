-- ============================================================
-- export_all_results.sql
-- Runs all 5 Sales Analysis queries and saves each result
-- directly as a CSV into the results/ folder.
--
-- HOW TO RUN (Terminal, not pgAdmin/Beekeeper query editor):
--   1. Open Terminal
--   2. cd into your analytics folder, e.g.:
--        cd ~/Desktop/analytics
--   3. Run:
--        psql -U uday -d analytics -f export_all_results.sql
--   4. Enter your Postgres password if prompted
--
-- All 5 CSVs will appear inside the results/ folder automatically.
-- ============================================================

-- 1. Total Revenue
\copy (SELECT ROUND(SUM(oi.price),2) AS product_revenue, ROUND(SUM(oi.freight_value),2) AS shipping_revenue, ROUND(SUM(oi.price + oi.freight_value),2) AS total_customer_payment FROM order_items oi) TO 'results/01_total_revenue.csv' WITH CSV HEADER;

-- 2. Monthly Revenue Trend
\copy (SELECT DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS month, ROUND(SUM(oi.price + oi.freight_value)::NUMERIC, 2) AS monthly_revenue FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status NOT IN ('canceled', 'unavailable') GROUP BY month ORDER BY month) TO 'results/02_monthly_revenue_trend.csv' WITH CSV HEADER;

-- 3. Top 10 Products by Revenue
\copy (SELECT oi.product_id, SUM(oi.price) AS total_revenue, COUNT(*) AS units_sold FROM order_items oi GROUP BY oi.product_id ORDER BY total_revenue DESC LIMIT 10) TO 'results/03_top10_products.csv' WITH CSV HEADER;

-- 4. Top 10 Sellers by Revenue
\copy (SELECT oi.seller_id, SUM(oi.price) AS total_revenue, COUNT(DISTINCT oi.order_id) AS num_orders FROM order_items oi GROUP BY oi.seller_id ORDER BY total_revenue DESC LIMIT 10) TO 'results/04_top10_sellers.csv' WITH CSV HEADER;

-- 5. Average Order Value
\copy (WITH order_totals AS (SELECT order_id, SUM(price + freight_value) AS order_value FROM order_items GROUP BY order_id) SELECT ROUND(AVG(order_value)::NUMERIC, 2) AS avg_order_value FROM order_totals) TO 'results/05_avg_order_value.csv' WITH CSV HEADER;

-- Confirmation message
\echo 'All 5 CSVs exported to the results/ folder.'
