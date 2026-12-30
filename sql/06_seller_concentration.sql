-- Share of GMV that comes from the largest sellers.
WITH sellers_gmv AS (
    SELECT i.seller_id, SUM(i.price) AS gmv
    FROM base_orders b
    JOIN order_items i ON i.order_id = b.order_id
    GROUP BY i.seller_id
),
ranked AS (
    SELECT
        gmv,
        ROW_NUMBER() OVER (ORDER BY gmv DESC, seller_id) AS rn,
        COUNT(*)     OVER ()                             AS sellers,
        SUM(gmv)     OVER ()                             AS total_gmv
    FROM sellers_gmv
)
SELECT
    MAX(sellers)                                                                  AS sellers,
    ROUND(100.0 * SUM(CASE WHEN rn <= 0.01 * sellers THEN gmv END) / MAX(total_gmv), 1) AS top_1_pct_share,
    ROUND(100.0 * SUM(CASE WHEN rn <= 0.10 * sellers THEN gmv END) / MAX(total_gmv), 1) AS top_10_pct_share,
    ROUND(100.0 * SUM(CASE WHEN rn <= 0.20 * sellers THEN gmv END) / MAX(total_gmv), 1) AS top_20_pct_share
FROM ranked;
