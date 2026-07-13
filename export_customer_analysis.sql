-- ============================================================
-- export_customer_analysis.sql
-- Customer Analysis: total customers, repeat vs one-time,
-- customers by state, average spend per customer.
--
-- HOW TO RUN:
--   cd ~/Desktop/analytics
--   psql -U uday -d analytics -f export_customer_analysis.sql
-- ============================================================

-- 1. Total Customers (unique people, not unique customer_id rows)
\copy (SELECT COUNT(DISTINCT customer_unique_id) AS total_customers FROM customers) TO 'results/06_total_customers.csv' WITH CSV HEADER;

-- 2. Repeat vs One-Time Customers
\copy (WITH customer_order_counts AS (SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS num_orders FROM customers c JOIN orders o ON o.customer_id = c.customer_id WHERE o.order_status NOT IN ('canceled','unavailable') GROUP BY c.customer_unique_id) SELECT CASE WHEN num_orders = 1 THEN 'One-Time Customer' ELSE 'Repeat Customer' END AS customer_type, COUNT(*) AS num_customers, ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_customers FROM customer_order_counts GROUP BY customer_type) TO 'results/07_repeat_vs_onetime.csv' WITH CSV HEADER;

-- 3. Customers by State
\copy (SELECT customer_state, COUNT(DISTINCT customer_unique_id) AS num_customers FROM customers GROUP BY customer_state ORDER BY num_customers DESC) TO 'results/08_customers_by_state.csv' WITH CSV HEADER;

-- 4. Average Spend per Customer
\copy (WITH order_totals AS (SELECT o.order_id, c.customer_unique_id, SUM(oi.price + oi.freight_value) AS order_value FROM orders o JOIN customers c ON c.customer_id = o.customer_id JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status NOT IN ('canceled','unavailable') GROUP BY o.order_id, c.customer_unique_id), customer_totals AS (SELECT customer_unique_id, SUM(order_value) AS total_spend FROM order_totals GROUP BY customer_unique_id) SELECT ROUND(AVG(total_spend)::NUMERIC, 2) AS avg_spend_per_customer FROM customer_totals) TO 'results/09_avg_spend_per_customer.csv' WITH CSV HEADER;

-- 5. Top 10 Customers by Total Spend
\copy (WITH order_totals AS (SELECT o.order_id, c.customer_unique_id, SUM(oi.price + oi.freight_value) AS order_value FROM orders o JOIN customers c ON c.customer_id = o.customer_id JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status NOT IN ('canceled','unavailable') GROUP BY o.order_id, c.customer_unique_id) SELECT customer_unique_id, ROUND(SUM(order_value)::NUMERIC, 2) AS total_spend, COUNT(DISTINCT order_id) AS num_orders FROM order_totals GROUP BY customer_unique_id ORDER BY total_spend DESC LIMIT 10) TO 'results/10_top10_customers.csv' WITH CSV HEADER;

\echo 'Customer analysis CSVs (06-10) exported to results/ folder.'
