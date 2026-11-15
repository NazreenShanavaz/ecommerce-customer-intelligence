use olist_ecommerce;

-- Who are our highest-value customers?
SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.price) AS total_spending
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY c.customer_unique_id
ORDER BY total_spending DESC
LIMIT 10;

-- Who are our most valuable repeat customers?
SELECT 
	c.customer_unique_id,
    count(distinct o.order_id) as total_orders,
    SUM(oi.price) as total_spending
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY c.customer_unique_id 
having total_orders>1
order by total_spending desc
limit 10;

-- top 10 sellers by total revenue.
SELECT 
	oi.seller_id,
    s.seller_city,
    s.seller_state,
    sum(oi.price) as revenue
FROM order_items oi
JOIN sellers s
	ON oi.seller_id = s.seller_id
GROUP BY oi.seller_id, s.seller_city, s.seller_state
order by revenue desc
limit 10;

-- Which products are frequently purchased together?
select 
	oi1.product_id AS product_1,
	oi2.product_id AS product_2,
    count(distinct oi1.order_id) as times_purchased_together
from order_items oi1
join order_items oi2
	on oi1.order_id=oi2.order_id
where oi1.product_id<oi2.product_id
group by oi1.product_id,oi2.product_id
order by times_purchased_together desc
limit 10;

-- Payment behaviour
WITH payment_summary AS (
    SELECT
        order_id,
        COUNT(*) AS payment_count
    FROM payments
    GROUP BY order_id
)

SELECT
    COUNT(*) AS total_orders,

    SUM(CASE
        WHEN payment_count = 1 THEN 1
        ELSE 0
    END) AS single_payment_orders,

    SUM(CASE
        WHEN payment_count > 1 THEN 1
        ELSE 0
    END) AS multiple_payment_orders,

    ROUND(
        100.0 * SUM(CASE
            WHEN payment_count > 1 THEN 1
            ELSE 0
        END) / COUNT(*), 2
    ) AS multiple_payment_percentage

FROM payment_summary;

-- Customers who purchase again within 30 days
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp,

        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
        ) AS purchase_number

    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
),

purchase_intervals AS (
    SELECT
        customer_unique_id,
        MAX(CASE
            WHEN purchase_number = 1
            THEN order_purchase_timestamp
        END) AS first_purchase,

        MAX(CASE
            WHEN purchase_number = 2
            THEN order_purchase_timestamp
        END) AS second_purchase

    FROM customer_orders
    WHERE purchase_number <= 2
    GROUP BY customer_unique_id
    HAVING COUNT(*) = 2
)

SELECT
    customer_unique_id,
    first_purchase,
    second_purchase,
    DATEDIFF(second_purchase, first_purchase) AS days_between_purchases

FROM purchase_intervals
WHERE DATEDIFF(second_purchase, first_purchase) <= 30
ORDER BY days_between_purchases desc
limit 10;

-- Seller performance comparison
WITH seller_performance AS (
    SELECT
        seller_id,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(price) AS total_revenue,
        SUM(price) / COUNT(DISTINCT order_id) AS avg_order_value
    FROM order_items
    GROUP BY seller_id
)

SELECT
    seller_id,
    total_orders,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(avg_order_value, 2) AS avg_order_value
FROM seller_performance
ORDER BY total_orders DESC
LIMIT 10;

-- Seller contribution to total revenue
WITH seller_revenue AS (
    SELECT
        seller_id,
        SUM(price) AS total_revenue
    FROM order_items
    GROUP BY seller_id
),

seller_analysis AS (
    SELECT
        seller_id,
        total_revenue,

        SUM(total_revenue) OVER () AS marketplace_revenue,

        RANK() OVER (
            ORDER BY total_revenue DESC
        ) AS seller_rank

    FROM seller_revenue
)

SELECT
    seller_id,
    ROUND(total_revenue, 2) AS seller_revenue,
    ROUND(marketplace_revenue, 2) AS marketplace_revenue,
    ROUND(
        total_revenue * 100.0 / marketplace_revenue, 2
    ) AS revenue_contribution_pct,
    seller_rank
FROM seller_analysis
ORDER BY seller_rank
LIMIT 10;

-- Product category performance
SELECT
    COALESCE(t.product_category_name_english,
             p.product_category_name) AS product_category,
    COUNT(*) AS items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS average_selling_price
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN product_category_translation t
    ON p.product_category_name = t.product_category_name
GROUP BY
    COALESCE(t.product_category_name_english,
             p.product_category_name)
ORDER BY average_selling_price DESC;

-- Customer spending by state
SELECT
    c.customer_state,
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT c.customer_unique_id),
        2
    ) AS avg_revenue_per_customer
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY c.customer_state
ORDER BY total_revenue DESC;

-- Which customers contribute to the top 20% of total revenue
WITH customer_revenue AS (
    SELECT
        c.customer_unique_id,
        SUM(oi.price) AS total_spending
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
),

customer_contribution AS (
    SELECT
        customer_unique_id,
        total_spending,
        SUM(total_spending) OVER () AS marketplace_revenue,
        SUM(total_spending) OVER (
            ORDER BY total_spending DESC, customer_unique_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_revenue
    FROM customer_revenue
)
SELECT
    customer_unique_id,
    ROUND(total_spending, 2) AS total_spending,
    ROUND(
        cumulative_revenue / marketplace_revenue * 100,
        2
    ) AS cumulative_revenue_percentage
FROM customer_contribution
WHERE cumulative_revenue - total_spending < marketplace_revenue * 0.20
ORDER BY total_spending DESC;

-- Which sellers have the highest order cancellation rates?
WITH seller_orders AS (
    SELECT
        oi.seller_id,
        o.order_id,
        o.order_status
    FROM order_items oi
    JOIN orders o
        ON oi.order_id = o.order_id
    GROUP BY
        oi.seller_id,
        o.order_id,
        o.order_status
),

seller_performance AS (
    SELECT
        seller_id,
        COUNT(*) AS total_orders,
        SUM(
            CASE
                WHEN order_status = 'canceled' THEN 1
                ELSE 0
            END
        ) AS canceled_orders
    FROM seller_orders
    GROUP BY seller_id
)

SELECT
    seller_id,
    total_orders,
    canceled_orders,
    ROUND(
        canceled_orders * 100.0 / total_orders,
        2
    ) AS cancellation_rate
FROM seller_performance
WHERE total_orders >= 10
ORDER BY cancellation_rate DESC
LIMIT 10;