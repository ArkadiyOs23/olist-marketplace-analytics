-- Marketplace revenue per order at different commission rates.
-- The data has no commission. 10, 15 and 20% are my scenarios.
WITH orders_agg AS (
    SELECT
        COUNT(*)        AS orders,
        SUM(t.gmv)      AS gmv,
        SUM(t.freight)  AS freight
    FROM base_orders b
    JOIN order_totals t ON t.order_id = b.order_id
),
rates AS (
    SELECT 0.10 AS commission_rate
    UNION ALL SELECT 0.15
    UNION ALL SELECT 0.20
)
SELECT
    ROUND(100 * r.commission_rate)                    AS commission_pct,
    ROUND(a.gmv / a.orders, 2)                        AS aov,
    ROUND(a.freight / a.orders, 2)                    AS freight_per_order,
    ROUND(100.0 * a.freight / a.gmv, 1)               AS freight_to_gmv_pct,
    ROUND(r.commission_rate * a.gmv / a.orders, 2)    AS commission_per_order,
    ROUND(r.commission_rate * a.gmv)                  AS commission_total
FROM orders_agg a
CROSS JOIN rates r
ORDER BY commission_pct;
