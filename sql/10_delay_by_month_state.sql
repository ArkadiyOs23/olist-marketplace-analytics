-- Late deliveries and reviews by month and state, for the dashboard.
SELECT
    b.purchase_month,
    b.customer_state,
    COUNT(*)                                                          AS orders,
    ROUND(SUM(t.gmv), 2)                                              AS gmv,
    SUM(CASE WHEN b.delay_days > 0 THEN 1 ELSE 0 END)                 AS late_orders,
    COUNT(r.review_score)                                             AS reviews,
    SUM(r.review_score)                                               AS score_sum,
    SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END)              AS bad_reviews
FROM base_orders b
JOIN order_totals t       ON t.order_id = b.order_id
LEFT JOIN last_reviews r  ON r.order_id = b.order_id
WHERE b.delay_days IS NOT NULL
GROUP BY b.purchase_month, b.customer_state
ORDER BY b.purchase_month, b.customer_state;
