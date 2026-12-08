-- Q1 Headline KPIs
SELECT COUNT(DISTINCT order_id) AS orders,
       COUNT(DISTINCT customer_unique_id) AS customers,
       ROUND(SUM(price), 2) AS revenue,
       ROUND(SUM(price) / COUNT(DISTINCT order_id), 2) AS avg_order_value,
       ROUND(AVG(freight_value), 2) AS avg_item_freight
FROM order_analytics;

-- Q2 Monthly revenue, growth and running total (2017-01 to 2018-08)
WITH m AS (
  SELECT order_month, SUM(price) AS revenue
  FROM order_analytics
  WHERE order_year >= 2017 AND order_month <= '2018-08'
  GROUP BY order_month
)
SELECT order_month, ROUND(revenue, 2) AS revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY order_month))
             / LAG(revenue) OVER (ORDER BY order_month), 1) AS growth_pct,
       ROUND(SUM(revenue) OVER (ORDER BY order_month), 2) AS running_total
FROM m ORDER BY order_month;

-- Q3 Top 10 categories by revenue with share
SELECT category, ROUND(SUM(price), 2) AS revenue,
       ROUND(100.0 * SUM(price) / SUM(SUM(price)) OVER (), 1) AS share_pct
FROM order_analytics GROUP BY category
ORDER BY revenue DESC LIMIT 10;

-- Q4 State performance
WITH o AS (
  SELECT order_id, customer_state, SUM(price) AS order_revenue, MAX(delivery_days) AS delivery_days
  FROM order_analytics GROUP BY order_id, customer_state
)
SELECT customer_state, COUNT(*) AS orders, ROUND(SUM(order_revenue), 2) AS revenue,
       ROUND(AVG(delivery_days), 1) AS avg_delivery_days
FROM o GROUP BY customer_state ORDER BY revenue DESC;

-- Q5 Late vs on-time review score
WITH o AS (
  SELECT order_id, MAX(is_late) AS is_late, MAX(review_score) AS review_score
  FROM order_analytics GROUP BY order_id
)
SELECT CASE WHEN is_late = 1 THEN 'Late' ELSE 'On time' END AS delivery_status,
       COUNT(*) AS orders, ROUND(AVG(review_score), 2) AS avg_review
FROM o WHERE is_late IS NOT NULL
GROUP BY CASE WHEN is_late = 1 THEN 'Late' ELSE 'On time' END;

-- Q6 Review score by delay length
WITH o AS (
  SELECT order_id, MAX(delay_days) AS delay_days, MAX(review_score) AS review_score
  FROM order_analytics GROUP BY order_id
), g AS (
  SELECT review_score,
         CASE WHEN delay_days <= 0 THEN '1. On time or early'
              WHEN delay_days <= 3 THEN '2. 1-3 days late'
              WHEN delay_days <= 7 THEN '3. 4-7 days late'
              ELSE '4. 8+ days late' END AS delay_group
  FROM o WHERE delay_days IS NOT NULL
)
SELECT delay_group, COUNT(*) AS orders, ROUND(AVG(review_score), 2) AS avg_review
FROM g GROUP BY delay_group ORDER BY delay_group;

-- Q7 Top 10 sellers with rank
WITH s AS (
  SELECT seller_id, seller_state, SUM(price) AS revenue, COUNT(DISTINCT order_id) AS orders
  FROM order_analytics GROUP BY seller_id, seller_state
)
SELECT RANK() OVER (ORDER BY revenue DESC) AS seller_rank,
       seller_id, seller_state, orders, ROUND(revenue, 2) AS revenue
FROM s ORDER BY seller_rank LIMIT 10;

-- Q8 Top 3 categories in the 5 biggest states
WITH top_states AS (
  SELECT customer_state FROM order_analytics
  GROUP BY customer_state ORDER BY SUM(price) DESC LIMIT 5
), r AS (
  SELECT a.customer_state, a.category, SUM(a.price) AS revenue,
         ROW_NUMBER() OVER (PARTITION BY a.customer_state ORDER BY SUM(a.price) DESC) AS rn
  FROM order_analytics a JOIN top_states t ON t.customer_state = a.customer_state
  GROUP BY a.customer_state, a.category
)
SELECT customer_state, rn, category, ROUND(revenue, 2) AS revenue
FROM r WHERE rn <= 3 ORDER BY customer_state, rn;

-- Q9 Payment type mix
WITH o AS (
  SELECT order_id, MAX(payment_type) AS payment_type,
         MAX(installments) AS installments, SUM(price) AS order_revenue
  FROM order_analytics GROUP BY order_id
)
SELECT payment_type, COUNT(*) AS orders, ROUND(AVG(order_revenue), 2) AS avg_order_value,
       ROUND(AVG(installments), 1) AS avg_installments
FROM o WHERE payment_type IS NOT NULL
GROUP BY payment_type ORDER BY orders DESC;

-- Q10 Repeat customer rate
WITH c AS (
  SELECT customer_unique_id, COUNT(DISTINCT order_id) AS orders
  FROM order_analytics GROUP BY customer_unique_id
)
SELECT COUNT(*) AS customers,
       SUM(CASE WHEN orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
       ROUND(100.0 * SUM(CASE WHEN orders > 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS repeat_pct
FROM c;

-- Q11 Lowest rated categories with at least 500 orders
WITH o AS (
  SELECT category, order_id, MAX(review_score) AS review_score, MAX(is_late) AS is_late
  FROM order_analytics GROUP BY category, order_id
)
SELECT category, COUNT(*) AS orders, ROUND(AVG(review_score), 2) AS avg_review,
       ROUND(100.0 * AVG(is_late), 1) AS late_pct
FROM o GROUP BY category HAVING COUNT(*) >= 500
ORDER BY avg_review LIMIT 10;
