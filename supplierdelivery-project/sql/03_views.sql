-- ============================================================================
-- 03_views.sql: Power BI Ready Views
-- ============================================================================

CREATE OR REPLACE VIEW vw_supplier_scorecard AS
WITH supplier_metrics AS (
    SELECT 
        s.supplier_id,
        s.supplier_name,
        s.city,
        s.tier,
        COUNT(f.order_id) AS total_orders,
        SUM(CASE WHEN f.delivery_status = 'Delivered' THEN 1 ELSE 0 END) AS completed_orders,
        SUM(CASE WHEN f.delivery_status = 'Pending' THEN 1 ELSE 0 END) AS pending_orders,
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
    DENSE_RANK() OVER (ORDER BY (0.60 * otif_rate + 0.40 * on_time_rate) DESC) AS supplier_rank,
    supplier_id,
    supplier_name,
    city,
    tier,
    total_orders,
    completed_orders,
    pending_orders,
    on_time_rate,
    in_full_rate,
    otif_rate,
    avg_delay_days,
    total_spend_inr,
    ROUND((0.60 * otif_rate + 0.40 * on_time_rate), 2) AS composite_score
FROM supplier_metrics;
