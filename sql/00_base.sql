-- Delivered orders purchased from 2017-01-01 to 2018-08-31.
-- customer_id is new for each order. customer_unique_id identifies the person.
CREATE OR REPLACE VIEW base_orders AS
SELECT
    o.order_id,
    c.customer_unique_id,
    c.customer_state,
    o.order_purchase_timestamp                                AS purchased_at,
    CAST(DATE_TRUNC('month', o.order_purchase_timestamp) AS DATE) AS purchase_month,
    CAST(o.order_delivered_customer_date AS DATE)             AS delivered_date,
    CAST(o.order_estimated_delivery_date AS DATE)             AS promised_date,
    o.order_delivered_carrier_date                            AS handed_to_carrier_at,
    CAST(o.order_delivered_customer_date AS DATE)
        - CAST(o.order_estimated_delivery_date AS DATE)       AS delay_days
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';

-- One row per order, so joins do not duplicate orders.
CREATE OR REPLACE VIEW order_totals AS
SELECT
    order_id,
    SUM(price)               AS gmv,
    SUM(freight_value)       AS freight,
    MAX(shipping_limit_date) AS shipping_limit_at
FROM order_items
GROUP BY order_id;

-- Some orders have several reviews. Keep the latest one.
CREATE OR REPLACE VIEW last_reviews AS
SELECT order_id, review_score
FROM (
    SELECT
        order_id,
        review_score,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY review_answer_timestamp DESC, review_id
        ) AS rn
    FROM order_reviews
) t
WHERE rn = 1;
