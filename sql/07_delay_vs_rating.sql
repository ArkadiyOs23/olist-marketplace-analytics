-- Review score by how many days late the order arrived.
SELECT
    CASE
        WHEN b.delay_days <= 0  THEN '0. on time'
        WHEN b.delay_days <= 3  THEN '1. 1-3 days'
        WHEN b.delay_days <= 7  THEN '2. 4-7 days'
        WHEN b.delay_days <= 14 THEN '3. 8-14 days'
        ELSE                         '4. 15+ days'
    END                                                                       AS delay_group,
    COUNT(*)                                                                  AS orders,
    ROUND(AVG(r.review_score), 2)                                             AS avg_score,
    ROUND(100.0 * AVG(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END), 1)    AS bad_pct
FROM base_orders b
JOIN last_reviews r ON r.order_id = b.order_id
WHERE b.delay_days IS NOT NULL
GROUP BY 1
ORDER BY 1;
