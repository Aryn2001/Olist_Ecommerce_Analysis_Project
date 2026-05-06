use olist_project;

-- total revenue
 
SELECT 
    ROUND(SUM(payment_value), 2) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(AVG(payment_value), 2) AS avg_order_value
FROM order_payments;

-- monthly revenue

SELECT 
    YEAR(o.order_purchase_date) AS year,
    MONTH(o.order_purchase_date) AS month_number,
    MONTHNAME(o.order_purchase_date) AS month_name,
    ROUND(SUM(op.payment_value), 2) AS monthly_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
JOIN order_payments op ON o.order_id = op.order_id
WHERE o.order_status = 'delivered'
AND o.order_purchase_date IS NOT NULL
GROUP BY year, month_number, month_name
ORDER BY year, month_number;

-- top 10 product categories

select
	ct.product_category_name_english as category,
    count(distinct oi.order_id) as total_orders,
    round(sum(op.payment_value), 2) as total_revenue,
    round(avg(op.payment_value), 2) as average_revenue
from order_items oi
join order_payments op on oi.order_id = op.order_id
JOIN products p ON oi.product_id = p.product_id
JOIN category_translation ct ON p.product_category_name = ct.product_category_name
GROUP BY category
ORDER BY total_revenue DESC
LIMIT 10;  

-- top 10 states by orders

SELECT 
    c.customer_state AS state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS total_customers,
    ROUND(SUM(op.payment_value), 2) AS total_revenue,
    ROUND(AVG(op.payment_value), 2) AS avg_order_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_payments op ON o.order_id = op.order_id
WHERE o.order_status = 'delivered'
GROUP BY state
ORDER BY total_orders DESC
LIMIT 10; 

-- payment method analysis

select
	payment_type as payment_method,
    count(distinct order_id) as total_transactions,
    round(sum(payment_value), 2) as total_revenue,
    round(avg(payment_value), 2) as avg_payment_value,
    round(count(distinct order_id) * 100.0 / 
		(select count(distinct order_id)
        from order_payments), 2) as percentage_share
	from order_payments
    group by payment_type
    order by total_transactions desc;
    
-- delivery days

SELECT 
    ROUND(AVG(DATEDIFF(order_delivered_date, 
              order_purchase_date)), 1) AS avg_delivery_days,
    ROUND(MIN(DATEDIFF(order_delivered_date, 
              order_purchase_date)), 1) AS min_delivery_days,
    ROUND(MAX(DATEDIFF(order_delivered_date, 
              order_purchase_date)), 1) AS max_delivery_days,
    COUNT(CASE WHEN DATEDIFF(order_delivered_date, 
              order_purchase_date) <= 7 
              THEN 1 END) AS delivered_within_7_days,
    COUNT(CASE WHEN DATEDIFF(order_delivered_date, 
              order_purchase_date) <= 14 
              THEN 1 END) AS delivered_within_14_days,
    COUNT(CASE WHEN DATEDIFF(order_delivered_date, 
              order_purchase_date) > 30 
              THEN 1 END) AS delivered_after_30_days
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_date IS NOT NULL
AND order_purchase_date IS NOT NULL; 

-- late delivery analysis

SELECT 
    CASE 
        WHEN order_delivered_date <= order_estimated_date 
        THEN 'On Time'
        ELSE 'Late'
    END AS delivery_status,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(COUNT(DISTINCT o.order_id) * 100.0 / 
        (SELECT COUNT(*) FROM orders 
         WHERE order_status = 'delivered'
         AND order_delivered_date IS NOT NULL
         AND order_estimated_date IS NOT NULL), 2) AS percentage,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM orders o
LEFT JOIN order_reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
AND o.order_delivered_date IS NOT NULL
AND o.order_estimated_date IS NOT NULL
GROUP BY delivery_status
ORDER BY total_orders DESC;

-- review score analysis

SELECT 
    r.review_score,
    COUNT(r.review_id) AS total_reviews,
    ROUND(COUNT(r.review_id) * 100.0 / 
        (SELECT COUNT(*) FROM order_reviews), 2) AS percentage,
    ROUND(AVG(DATEDIFF(o.order_delivered_date,
              o.order_purchase_date)), 1) AS avg_delivery_days
FROM order_reviews r
LEFT JOIN orders o ON r.order_id = o.order_id
GROUP BY r.review_score
ORDER BY r.review_score DESC;
    
-- top 10 sellers by revenue

SELECT 
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(op.payment_value), 2) AS total_revenue,
    ROUND(AVG(op.payment_value), 2) AS avg_order_value,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM sellers s
JOIN order_items oi ON s.seller_id = oi.seller_id
JOIN order_payments op ON oi.order_id = op.order_id
LEFT JOIN order_reviews r ON oi.order_id = r.order_id
GROUP BY s.seller_id, s.seller_city, s.seller_state
ORDER BY total_revenue DESC
LIMIT 10;

-- revenue by year

SELECT 
    YEAR(o.order_purchase_date) AS year,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS total_customers,
    ROUND(SUM(op.payment_value), 2) AS total_revenue,
    ROUND(AVG(op.payment_value), 2) AS avg_order_value,
    ROUND((SUM(op.payment_value) - LAG(SUM(op.payment_value)) 
        OVER (ORDER BY YEAR(o.order_purchase_date))) * 100.0 / 
        LAG(SUM(op.payment_value)) 
        OVER (ORDER BY YEAR(o.order_purchase_date)), 2) AS yoy_growth_percent
FROM orders o
JOIN order_payments op ON o.order_id = op.order_id
WHERE o.order_status = 'delivered'
AND o.order_purchase_date IS NOT NULL
GROUP BY year
ORDER BY year;

