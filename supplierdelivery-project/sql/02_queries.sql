-- ============================================================================
-- 02_queries.sql: Analytical Queries & Supplier Scorecard Verification
-- ============================================================================

-- 1. Overall Supply Chain KPI Summary (Delivered Orders)
SELECT 
    COUNT(order_id) AS total_orders,
    SUM(CASE WHEN delivery_status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    SUM(CASE WHEN delivery_status = 'Pending' THEN 1 ELSE 0 END) AS pending_orders,
    ROUND(AVG(CASE WHEN delivery_status = 'Delivered' THEN is_on_time END) * 100, 2) AS overall_ontime_pct,
    ROUND(AVG(CASE WHEN delivery_status = 'Delivered' THEN is_in_full END) * 100, 2) AS overall_infull_pct,
    ROUND(AVG(CASE WHEN delivery_status = 'Delivered' THEN is_otif END) * 100, 2) AS overall_otif_pct,
    ROUND(AVG(CASE WHEN delivery_status = 'Delivered' THEN late_days END), 2) AS avg_late_days
FROM fact_purchase_orders;

-- 2. Supplier Scorecard & Ranking Query
-- Composite Score Formula: (0.60 * OTIF_Rate) + (0.40 * On_Time_Rate)
WITH supplier_metrics AS (
    SELECT 
        s.supplier_id,
        s.supplier_name,
        s.city,
        s.tier,
        COUNT(f.order_id) AS total_orders,
        SUM(CASE WHEN f.delivery_status = 'Delivered' THEN 1 ELSE 0 END) AS completed_orders,
        ROUND(AVG(CASE WHEN f.delivery_status = 'Delivered' THEN f.is_on_time END) * 100, 2) AS on_time_rate,
        ROUND(AVG(CASE WHEN f.delivery_status = 'Delivered' THEN f.is_in_full END) * 100, 2) AS in_full_rate,
        ROUND(AVG(CASE WHEN f.delivery_status = 'Delivered' THEN f.is_otif END) * 100, 2) AS otif_rate,
        ROUND(AVG(CASE WHEN f.delivery_status = 'Delivered' THEN f.late_days END), 2) AS avg_delay_days,
        SUM(f.order_amount_inr) AS total_spend_inr
    FROM dim_supplier s
    LEFT JOIN fact_purchase_orders f ON s.supplier_id = f.supplier_id
    GROUP BY s.supplier_id, s.supplier_name, s.city, s.tier
)
SELECT 
    RANK() OVER (ORDER BY (0.60 * otif_rate + 0.40 * on_time_rate) DESC) AS supplier_rank,
    supplier_id,
    supplier_name,
    tier,
    completed_orders,
    on_time_rate,
    in_full_rate,
    otif_rate,
    avg_delay_days,
    ROUND((0.60 * otif_rate + 0.40 * on_time_rate), 2) AS composite_score,
    CASE 
        WHEN (0.60 * otif_rate + 0.40 * on_time_rate) >= 75 THEN 'Gold Partner'
        WHEN (0.60 * otif_rate + 0.40 * on_time_rate) >= 60 THEN 'Silver Partner'
        ELSE 'At-Risk / Review Needed'
    END AS performance_tier
FROM supplier_metrics
ORDER BY supplier_rank;

-- 3. Monthly Trend of OTIF and Delays
SELECT 
    TO_CHAR(order_date, 'YYYY-MM') AS order_month,
    COUNT(order_id) AS total_orders,
    ROUND(AVG(is_otif) * 100, 2) AS monthly_otif_pct,
    ROUND(AVG(late_days), 2) AS avg_delay_days
FROM fact_purchase_orders
WHERE delivery_status = 'Delivered'
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY order_month;
