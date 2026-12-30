-- Share of repeat buyers and time to the second order.
-- repeat_12m_pct covers buyers whose first order was before 2017-09-01.
-- The data does not cover 12 full months for anyone later.
WITH ranked AS (
    SELECT
        customer_unique_id,
        CAST(purchased_at AS DATE)                          AS purchase_date,
        ROW_NUMBER() OVER w                                 AS order_num,
        CAST(LEAD(purchased_at) OVER w AS DATE)             AS next_purchase_date
    FROM base_orders
    WINDOW w AS (PARTITION BY customer_unique_id ORDER BY purchased_at, order_id)
),
buyers_agg AS (
    SELECT
        customer_unique_id,
        COUNT(*)                                            AS orders,
        COUNT(DISTINCT purchase_date)                       AS purchase_days,
        MIN(purchase_date)                                  AS first_date,
        MIN(CASE WHEN order_num = 1
                 THEN next_purchase_date - purchase_date END) AS days_to_second
    FROM ranked
    GROUP BY customer_unique_id
)
SELECT
    COUNT(*)                                                                      AS buyers,
    SUM(CASE WHEN orders >= 2 THEN 1 ELSE 0 END)                                  AS repeat_buyers,
    ROUND(100.0 * AVG(CASE WHEN orders >= 2 THEN 1 ELSE 0 END), 1)                AS repeat_pct,
    ROUND(100.0 * AVG(CASE WHEN purchase_days >= 2 THEN 1 ELSE 0 END), 1)         AS other_day_pct,
    ROUND(100.0 * SUM(CASE WHEN days_to_second = 0 THEN 1 ELSE 0 END)
          / SUM(CASE WHEN orders >= 2 THEN 1 ELSE 0 END), 1)                      AS same_day_share_pct,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_second)                   AS median_days_to_second,
    ROUND(100.0 * AVG(CASE WHEN first_date >= DATE '2017-09-01' THEN NULL
                           WHEN days_to_second <= 365 THEN 1 ELSE 0 END), 1)      AS repeat_12m_pct
FROM buyers_agg;
