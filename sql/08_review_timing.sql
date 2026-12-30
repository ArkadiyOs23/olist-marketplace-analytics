-- Did the customer answer the survey before or after the order arrived?
WITH last_answers AS (
    SELECT order_id, review_score, review_answer_timestamp
    FROM (
        SELECT
            order_id,
            review_score,
            review_answer_timestamp,
            ROW_NUMBER() OVER (
                PARTITION BY order_id
                ORDER BY review_answer_timestamp DESC, review_id
            ) AS rn
        FROM order_reviews
    ) t
    WHERE rn = 1
)
SELECT
    CASE WHEN b.delay_days > 0 THEN 1 ELSE 0 END                              AS is_late,
    CASE WHEN CAST(a.review_answer_timestamp AS DATE) < b.delivered_date
         THEN 'before delivery' ELSE 'after delivery' END                       AS answered,
    COUNT(*)                                                                  AS orders,
    ROUND(AVG(a.review_score), 2)                                             AS avg_score,
    ROUND(100.0 * AVG(CASE WHEN a.review_score <= 2 THEN 1 ELSE 0 END), 1)    AS bad_pct
FROM base_orders b
JOIN last_answers a ON a.order_id = b.order_id
WHERE b.delay_days IS NOT NULL
GROUP BY 1, 2
ORDER BY 1, 2;
