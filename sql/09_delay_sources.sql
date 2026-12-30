-- Late orders split by whether the seller handed the parcel over on time.
SELECT
    CASE WHEN b.handed_to_carrier_at > t.shipping_limit_at
         THEN 'seller late' ELSE 'seller on time' END        AS seller_handover,
    COUNT(*)                                                                  AS orders,
    SUM(CASE WHEN b.delay_days > 0 THEN 1 ELSE 0 END)                         AS late_orders,
    ROUND(100.0 * AVG(CASE WHEN b.delay_days > 0 THEN 1 ELSE 0 END), 1)       AS late_pct,
    ROUND(100.0 * SUM(CASE WHEN b.delay_days > 0 THEN 1 ELSE 0 END)
          / SUM(SUM(CASE WHEN b.delay_days > 0 THEN 1 ELSE 0 END)) OVER (), 1) AS share_of_late_pct
FROM base_orders b
JOIN order_totals t ON t.order_id = b.order_id
WHERE b.delay_days IS NOT NULL
  AND b.handed_to_carrier_at IS NOT NULL
GROUP BY 1
ORDER BY 1;
