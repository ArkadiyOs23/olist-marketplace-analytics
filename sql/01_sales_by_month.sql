-- Orders, GMV and average order value by month.
SELECT
    b.purchase_month,
    COUNT(*)                           AS orders,
    ROUND(SUM(t.gmv), 2)               AS gmv,
    ROUND(SUM(t.gmv) / COUNT(*), 2)    AS aov
FROM base_orders b
JOIN order_totals t ON t.order_id = b.order_id
GROUP BY b.purchase_month
ORDER BY b.purchase_month;
