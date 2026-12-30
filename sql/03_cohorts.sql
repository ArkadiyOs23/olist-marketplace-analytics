-- Share of each cohort that ordered in month N after the first purchase.
WITH first_month AS (
    SELECT customer_unique_id, MIN(purchase_month) AS cohort_month
    FROM base_orders
    GROUP BY customer_unique_id
),
activity AS (
    SELECT DISTINCT
        f.cohort_month,
        b.customer_unique_id,
        (EXTRACT(YEAR FROM b.purchase_month) - EXTRACT(YEAR FROM f.cohort_month)) * 12
          + EXTRACT(MONTH FROM b.purchase_month) - EXTRACT(MONTH FROM f.cohort_month) AS month_num
    FROM base_orders b
    JOIN first_month f ON f.customer_unique_id = b.customer_unique_id
),
cohort_size AS (
    SELECT cohort_month, COUNT(*) AS cohort_buyers
    FROM first_month
    GROUP BY cohort_month
)
SELECT
    a.cohort_month,
    s.cohort_buyers,
    CAST(a.month_num AS INT)                         AS month_num,
    COUNT(*)                                         AS active_buyers,
    ROUND(100.0 * COUNT(*) / s.cohort_buyers, 2)     AS retention_pct
FROM activity a
JOIN cohort_size s ON s.cohort_month = a.cohort_month
GROUP BY a.cohort_month, s.cohort_buyers, a.month_num
ORDER BY a.cohort_month, month_num;
