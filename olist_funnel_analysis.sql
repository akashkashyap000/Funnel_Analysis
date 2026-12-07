-- Olist funnel analysis
-- Postgres. Tables: orders, payments, reviews, items, customers

-- sanity check on row counts
SELECT 'orders' AS tbl, COUNT(*) FROM orders
UNION ALL SELECT 'payments',  COUNT(*) FROM payments
UNION ALL SELECT 'reviews',   COUNT(*) FROM reviews
UNION ALL SELECT 'items',     COUNT(*) FROM items
UNION ALL SELECT 'customers', COUNT(*) FROM customers;


-- 1. order status mix
SELECT
    order_status,
    COUNT(*) AS orders,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct
FROM orders
GROUP BY order_status
ORDER BY orders DESC;


-- 2. funnel: placed -> approved -> handed to carrier -> delivered
WITH funnel AS (
    SELECT
        COUNT(*)                              AS placed,
        COUNT(order_approved_at)              AS approved,
        COUNT(order_delivered_carrier_date)   AS shipped,
        COUNT(order_delivered_customer_date)  AS delivered
    FROM orders
)
SELECT
    placed,
    approved,  placed   - approved  AS lost_at_approval,
    shipped,   approved - shipped   AS lost_at_shipping,
    delivered, shipped  - delivered AS lost_in_transit,
    ROUND(100.0 * delivered / placed, 2) AS end_to_end_pct
FROM funnel;


-- 3. on-time vs late
-- compare on date, estimated_delivery_date has no time component
WITH delivered AS (
    SELECT
        order_id,
        CASE WHEN order_delivered_customer_date::date <= order_estimated_delivery_date::date
             THEN 'on_time' ELSE 'late' END AS delivery_status
    FROM orders
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
)
SELECT
    delivery_status,
    COUNT(*) AS orders,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct
FROM delivered
GROUP BY delivery_status;


-- 4. revenue by payment type
-- one order can have multiple payment rows (vouchers + card etc),
-- so AOV here is per order within that payment type, not per payment row
WITH by_type AS (
    SELECT
        payment_type,
        order_id,
        SUM(payment_value::numeric) AS order_value
    FROM payments
    GROUP BY payment_type, order_id
)
SELECT
    payment_type,
    COUNT(*)                     AS orders,
    ROUND(SUM(order_value), 2)   AS revenue,
    ROUND(AVG(order_value), 2)   AS aov,
    ROUND(100.0 * SUM(order_value) / SUM(SUM(order_value)) OVER (), 2) AS revenue_share_pct
FROM by_type
GROUP BY payment_type
ORDER BY revenue DESC;


-- 5. headline numbers
-- AOV = revenue / orders. AVG(payment_value) would understate it
-- because split payments get counted as separate rows
SELECT
    COUNT(DISTINCT order_id)                               AS orders,
    ROUND(SUM(payment_value::numeric), 2)                           AS revenue,
    ROUND(SUM(payment_value::numeric) / COUNT(DISTINCT order_id), 2) AS aov
FROM payments;


-- 6. review score distribution
SELECT
    review_score,
    COUNT(*) AS reviews,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct
FROM reviews
GROUP BY review_score
ORDER BY review_score DESC;


-- 7. does late delivery hurt reviews?
-- a few orders have more than one review, take the avg per order first
-- so they don't get double weight
WITH order_reviews AS (
    SELECT order_id, AVG(review_score::numeric) AS score
    FROM reviews
    GROUP BY order_id
),
delivered AS (
    SELECT
        order_id,
        CASE WHEN order_delivered_customer_date::date <= order_estimated_delivery_date::date
             THEN 'on_time' ELSE 'late' END AS delivery_status
    FROM orders
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
)
SELECT
    d.delivery_status,
    COUNT(*)                 AS orders,
    ROUND(AVG(r.score), 2)   AS avg_score,
    ROUND(100.0 * AVG(CASE WHEN r.score <= 2 THEN 1 ELSE 0 END), 2) AS pct_1_2_star
FROM delivered d
JOIN order_reviews r USING (order_id)
GROUP BY d.delivery_status
ORDER BY avg_score DESC;


-- 8. value of canceled / unavailable orders
SELECT
    o.order_status,
    COUNT(DISTINCT o.order_id)  AS orders,
    ROUND(SUM(p.payment_value::numeric), 2) AS gmv_lost,
    ROUND(SUM(p.payment_value::numeric) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM orders o
JOIN payments p USING (order_id)
WHERE o.order_status IN ('canceled', 'unavailable')
GROUP BY o.order_status
ORDER BY gmv_lost DESC;


/*
Notes
-----
~99.4k orders, R$16.0M revenue

Funnel
  placed     99,441
  approved   99,281   (-160)
  shipped    97,658   (-1,623)  <- biggest leak, approval -> carrier handoff
  delivered  96,476   (-1,182)
  ~97% end to end

- ~8% of delivered orders arrive late
- late orders avg ~2.6 stars vs ~4.3 on time, by far the strongest driver of bad reviews
- credit card ~75% of orders and ~78% of revenue
- canceled + unavailable: fill in from query 8

Next: break the shipping drop by seller / category, and late deliveries by customer state.
*/
