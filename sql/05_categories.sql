-- GMV share, cumulative share, freight and late deliveries by category.
WITH items AS (
    SELECT
        b.order_id,
        COALESCE(tr.product_category_name_english, p.product_category_name, 'unknown') AS category,
        i.price,
        i.freight_value,
        b.delay_days
    FROM base_orders b
    JOIN order_items i               ON i.order_id = b.order_id
    LEFT JOIN products p             ON p.product_id = i.product_id
    LEFT JOIN category_translation tr ON tr.product_category_name = p.product_category_name
),
by_category AS (
    SELECT
        category,
        COUNT(DISTINCT order_id)                                             AS orders,
        SUM(price)                                                           AS gmv,
        SUM(freight_value)                                                   AS freight,
        COUNT(DISTINCT CASE WHEN delay_days > 0 THEN order_id END)           AS late_orders
    FROM items
    GROUP BY category
)
SELECT
    category,
    orders,
    ROUND(gmv, 2)                                                            AS gmv,
    ROUND(100.0 * gmv / SUM(gmv) OVER (), 1)                                 AS gmv_share_pct,
    ROUND(100.0 * SUM(gmv) OVER (ORDER BY gmv DESC) / SUM(gmv) OVER (), 1)   AS cum_share_pct,
    ROUND(100.0 * freight / gmv, 1)                                          AS freight_to_gmv_pct,
    ROUND(100.0 * late_orders / orders, 1)                                   AS late_pct
FROM by_category
ORDER BY gmv DESC;
