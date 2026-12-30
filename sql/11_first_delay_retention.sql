-- Do buyers come back less often after a late first order?
-- Counts a new order within 180 days after the first delivery.
-- Only buyers with all 180 days inside the data are included.
WITH ranked AS (
    SELECT
        customer_unique_id,
        purchased_at,
        delivered_date,
        delay_days,
        ROW_NUMBER() OVER (PARTITION BY customer_unique_id ORDER BY purchased_at, order_id) AS order_num
    FROM base_orders
),
first_orders AS (
    SELECT * FROM ranked
    WHERE order_num = 1 AND delay_days IS NOT NULL AND delivered_date <= DATE '2018-03-04'
)
SELECT
    CASE WHEN f.delay_days > 0 THEN 1 ELSE 0 END                     AS first_was_late,
    COUNT(*)                                                         AS buyers,
    SUM(CASE WHEN EXISTS (
            SELECT 1 FROM base_orders b
            WHERE b.customer_unique_id = f.customer_unique_id
              AND CAST(b.purchased_at AS DATE) >  f.delivered_date
              AND CAST(b.purchased_at AS DATE) <= f.delivered_date + 180
        ) THEN 1 ELSE 0 END)                                         AS returned_180d
FROM first_orders f
GROUP BY 1
ORDER BY 1;
