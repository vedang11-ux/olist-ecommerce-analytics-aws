DROP TABLE IF EXISTS order_analytics;
CREATE TABLE order_analytics AS
SELECT o.order_id, i.order_item_id,
       DATE(o.order_purchase_timestamp) AS purchase_date,
       o.order_month, o.order_year, o.delivery_days, o.delay_days, o.is_late,
       c.customer_unique_id, c.customer_state,
       i.product_id, p.category, i.seller_id, s.seller_state,
       i.price, i.freight_value,
       r.review_score, pm.payment_type, pm.installments
FROM orders o
JOIN items i ON i.order_id = o.order_id
JOIN customers c ON c.customer_id = o.customer_id
JOIN products p ON p.product_id = i.product_id
JOIN sellers s ON s.seller_id = i.seller_id
LEFT JOIN reviews r ON r.order_id = o.order_id
LEFT JOIN payments pm ON pm.order_id = o.order_id
WHERE o.order_status = 'delivered';
