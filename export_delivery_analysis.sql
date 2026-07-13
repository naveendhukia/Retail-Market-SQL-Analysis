-- ============================================================
-- export_delivery_analysis.sql
-- Delivery Analysis: avg delivery time, late deliveries %,
-- delivery time by state, fastest/slowest states.
--
-- HOW TO RUN:
--   cd ~/Desktop/analytics
--   psql -U uday -d analytics -f export_delivery_analysis.sql
-- ============================================================

-- 1. Average Delivery Time (overall)
\copy (SELECT ROUND(AVG(EXTRACT(EPOCH FROM (order_delivered_customer_date - order_purchase_timestamp)) / 86400)::NUMERIC, 1) AS avg_delivery_days FROM orders WHERE order_status = 'delivered') TO 'results/11_avg_delivery_time.csv' WITH CSV HEADER;

-- 2. Late Deliveries % (delivered after the estimated date)
\copy (SELECT COUNT(*) AS total_delivered, SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_deliveries, ROUND(100.0 * SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) / COUNT(*), 2) AS pct_late FROM orders WHERE order_status = 'delivered') TO 'results/12_late_deliveries_pct.csv' WITH CSV HEADER;

-- 3. Delivery Time by State
\copy (SELECT c.customer_state, COUNT(*) AS num_orders, ROUND(AVG(EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) / 86400)::NUMERIC, 1) AS avg_delivery_days FROM orders o JOIN customers c ON c.customer_id = o.customer_id WHERE o.order_status = 'delivered' GROUP BY c.customer_state ORDER BY avg_delivery_days ASC) TO 'results/13_delivery_time_by_state.csv' WITH CSV HEADER;

-- 4. Fastest 5 States
\copy (SELECT c.customer_state, ROUND(AVG(EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) / 86400)::NUMERIC, 1) AS avg_delivery_days FROM orders o JOIN customers c ON c.customer_id = o.customer_id WHERE o.order_status = 'delivered' GROUP BY c.customer_state ORDER BY avg_delivery_days ASC LIMIT 5) TO 'results/14_fastest_states.csv' WITH CSV HEADER;

-- 5. Slowest 5 States
\copy (SELECT c.customer_state, ROUND(AVG(EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) / 86400)::NUMERIC, 1) AS avg_delivery_days FROM orders o JOIN customers c ON c.customer_id = o.customer_id WHERE o.order_status = 'delivered' GROUP BY c.customer_state ORDER BY avg_delivery_days DESC LIMIT 5) TO 'results/15_slowest_states.csv' WITH CSV HEADER;

\echo 'Delivery analysis CSVs (11-15) exported to results/ folder.'
