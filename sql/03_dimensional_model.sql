/* =====================================================================
   03_dimensional_model.sql   (MySQL)

   Builds a star schema from the raw Olist tables:
     Dimensions : dim_customers, dim_products, dim_sellers, dim_orders
     Facts      : fact_order_items, fact_payments, fact_reviews

   Sections
     1. Validate the raw tables (keys, duplicates, orphans, customers, reviews, payments)
     2. Create and load the dimension tables
     3. Create and load the fact tables
     4. Investigate and correct invalid review dates
     5. Validate the finished model

   Statements are kept in their original order. Only comments, spacing
   and formatting were added.
   ===================================================================== */

USE olist_ecommerce;


/* =====================================================================
   1. VALIDATE THE RAW TABLES
   ===================================================================== */

-- ---------------------------------------------------------------------
-- 1.1 Quick uniqueness checks
-- ---------------------------------------------------------------------

-- Total rows vs distinct order IDs
SELECT COUNT(*), COUNT(DISTINCT order_id) FROM orders;

-- Total rows vs distinct review IDs
SELECT COUNT(*), COUNT(DISTINCT review_id) FROM reviews;

-- Reviews: total, unique and NULL review IDs
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT review_id) AS unique_review_ids,
    SUM(review_id IS NULL) AS null_review_ids
FROM reviews;

-- Duplicate category names in the translation table
SELECT
    product_category_name,
    COUNT(*) AS occurrences
FROM product_category_translation
GROUP BY product_category_name
HAVING COUNT(*) > 1;


-- ---------------------------------------------------------------------
-- 1.2 Duplicate primary keys
-- ---------------------------------------------------------------------

-- 1. Duplicate order IDs
SELECT order_id, COUNT(*)
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- 2. Duplicate customer IDs
SELECT customer_id, COUNT(*)
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- 3. Duplicate order item keys
SELECT order_id, order_item_id, COUNT(*)
FROM order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

-- 4. Payments: unique (order_id, payment_sequential) keys and NULL keys
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT CONCAT(order_id, '-', payment_sequential)) AS unique_keys,
    SUM(order_id IS NULL OR payment_sequential IS NULL) AS null_keys
FROM payments;

-- 5. Reviews: unique and NULL review IDs (repeated check)
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT review_id) AS unique_review_ids,
    SUM(review_id IS NULL) AS null_review_ids
FROM reviews;

-- 6. Duplicate product IDs
SELECT product_id, COUNT(*)
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;


-- ---------------------------------------------------------------------
-- 1.3 NULL keys across all tables
-- ---------------------------------------------------------------------
SELECT
    'orders' AS table_name,
    SUM(order_id IS NULL) AS null_keys
FROM orders

UNION ALL

SELECT
    'customers',
    SUM(customer_id IS NULL)
FROM customers

UNION ALL

SELECT
    'order_items',
    SUM(order_id IS NULL OR order_item_id IS NULL)
FROM order_items

UNION ALL

SELECT
    'payments',
    SUM(order_id IS NULL OR payment_sequential IS NULL)
FROM payments

UNION ALL

SELECT
    'products',
    SUM(product_id IS NULL)
FROM products

UNION ALL

SELECT
    'sellers',
    SUM(seller_id IS NULL)
FROM sellers

UNION ALL

SELECT
    'reviews',
    SUM(review_id IS NULL)
FROM reviews;

-- Duplicate seller IDs
SELECT seller_id, COUNT(*)
FROM sellers
GROUP BY seller_id
HAVING COUNT(*) > 1;


-- ---------------------------------------------------------------------
-- 1.4 Orphan checks: rows with no matching parent record
-- ---------------------------------------------------------------------

-- Order items with no matching product
SELECT COUNT(*) AS unmatched_products
FROM order_items oi
LEFT JOIN products p
ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Order items with no matching seller
SELECT COUNT(*) AS unmatched_sellers
FROM order_items oi
LEFT JOIN sellers s
ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;

-- Payments with no matching order
SELECT COUNT(*) AS unmatched_payments
FROM payments p
LEFT JOIN orders o
ON p.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Reviews with no matching order
SELECT COUNT(*) AS unmatched_reviews
FROM reviews r
LEFT JOIN orders o
ON r.order_id = o.order_id
WHERE o.order_id IS NULL;


-- ---------------------------------------------------------------------
-- 1.5 Customers: records vs unique people
-- ---------------------------------------------------------------------

-- Customer records vs unique customers
SELECT
    COUNT(*) AS customer_records,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers;

-- Category translation: total vs unique categories
SELECT
    COUNT(*) AS total_categories,
    COUNT(DISTINCT product_category_name) AS unique_categories
FROM product_category_translation;

-- Duplicate category names (repeated check)
SELECT
    product_category_name,
    COUNT(*) AS occurrences
FROM product_category_translation
GROUP BY product_category_name
HAVING COUNT(*) > 1;

-- Top 10 customers with several records, and how many states/cities they have
SELECT
    customer_unique_id,
    COUNT(*) AS customer_records,
    COUNT(DISTINCT customer_state) AS different_states,
    COUNT(DISTINCT customer_city) AS different_cities
FROM customers
GROUP BY customer_unique_id
HAVING COUNT(*) > 1
ORDER BY customer_records DESC
LIMIT 10;

-- Of the customers with several records, how many span multiple states/cities
SELECT
    COUNT(*) AS repeated_customers,
    SUM(different_states > 1) AS customers_with_multiple_states,
    SUM(different_cities > 1) AS customers_with_multiple_cities
FROM (
    SELECT
        customer_unique_id,
        COUNT(*) AS customer_records,
        COUNT(DISTINCT customer_state) AS different_states,
        COUNT(DISTINCT customer_city) AS different_cities
    FROM customers
    GROUP BY customer_unique_id
    HAVING COUNT(*) > 1
) AS customer_check;

-- Location consistency across all unique customers
SELECT
    COUNT(*) AS total_unique_customers,
    SUM(state_count > 1) AS multiple_states,
    SUM(city_count > 1) AS multiple_cities,
    SUM(state_count = 0) AS no_state,
    SUM(city_count = 0) AS no_city
FROM (
    SELECT
        customer_unique_id,
        COUNT(DISTINCT customer_state) AS state_count,
        COUNT(DISTINCT customer_city) AS city_count
    FROM customers
    GROUP BY customer_unique_id
) AS customer_locations;

-- Customers who appear in more than one state
SELECT
    customer_unique_id,
    COUNT(DISTINCT customer_state) AS state_count,
    GROUP_CONCAT(DISTINCT customer_state) AS states,
    COUNT(DISTINCT customer_city) AS city_count,
    GROUP_CONCAT(DISTINCT customer_city) AS cities
FROM customers
GROUP BY customer_unique_id
HAVING COUNT(DISTINCT customer_state) > 1
ORDER BY state_count DESC;


-- ---------------------------------------------------------------------
-- 1.6 Reviews: key structure
-- ---------------------------------------------------------------------

-- Rows, unique review IDs, unique orders and NULLs
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT review_id) AS unique_review_ids,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(review_id IS NULL) AS null_review_ids,
    SUM(order_id IS NULL) AS null_order_ids
FROM reviews;

-- Review IDs that appear more than once
SELECT
    review_id,
    COUNT(*) AS record_count,
    COUNT(DISTINCT order_id) AS order_count
FROM reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY record_count DESC
LIMIT 10;

-- Orders that have more than one review
SELECT
    order_id,
    COUNT(*) AS review_count
FROM reviews
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY review_count DESC
LIMIT 10;

-- Exact duplicates of (review_id, order_id)
SELECT
    review_id,
    order_id,
    COUNT(*) AS duplicate_count
FROM reviews
GROUP BY review_id, order_id
HAVING COUNT(*) > 1
LIMIT 10;


-- ---------------------------------------------------------------------
-- 1.7 Payments and reviews: composite key checks
-- ---------------------------------------------------------------------

-- Payments: unique (order_id, payment_sequential) combinations
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id, payment_sequential) AS unique_key_combinations,
    SUM(order_id IS NULL) AS null_order_ids,
    SUM(payment_sequential IS NULL) AS null_payment_sequences
FROM payments;

-- Duplicate (order_id, payment_sequential) pairs
SELECT
    order_id,
    payment_sequential,
    COUNT(*) AS duplicate_count
FROM payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1
LIMIT 10;

-- Reviews: unique (review_id, order_id) combinations
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT review_id, order_id) AS unique_key_combinations,
    SUM(review_id IS NULL) AS null_review_ids,
    SUM(order_id IS NULL) AS null_order_ids
FROM reviews;


/* =====================================================================
   2. DIMENSION TABLES
   ===================================================================== */

-- ---------------------------------------------------------------------
-- 2.1 dim_customers
-- ---------------------------------------------------------------------
CREATE TABLE dim_customers (
    customer_id VARCHAR(32) NOT NULL,
    customer_unique_id VARCHAR(32) NOT NULL,
    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state CHAR(2),

    PRIMARY KEY (customer_id)
);

INSERT INTO dim_customers (
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
)
SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM customers;

-- Check: row count and a sample
SELECT COUNT(*) AS total_customers
FROM dim_customers;

SELECT
    *
FROM
    dim_customers
LIMIT 10;


-- ---------------------------------------------------------------------
-- 2.2 dim_products (joined to the English category names)
-- ---------------------------------------------------------------------

-- Inspect the source table structures
DESCRIBE products;
DESCRIBE product_category_translation;

CREATE TABLE dim_products (
    product_id VARCHAR(32) NOT NULL,
    product_category_name VARCHAR(80),
    product_category_name_english VARCHAR(80),
    product_name_length INT,
    product_description_length INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT,

    PRIMARY KEY (product_id)
);

INSERT INTO dim_products (
    product_id,
    product_category_name,
    product_category_name_english,
    product_name_length,
    product_description_length,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
)
SELECT
    p.product_id,
    p.product_category_name,
    t.product_category_name_english,
    p.product_name_length,
    p.product_description_length,
    p.product_photos_qty,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm
FROM products p
LEFT JOIN product_category_translation t
    ON p.product_category_name = t.product_category_name;

-- Check: row count and a sample
SELECT COUNT(*) AS total_products
FROM dim_products;

SELECT *
FROM dim_products
LIMIT 10;


-- ---------------------------------------------------------------------
-- 2.3 dim_sellers
-- ---------------------------------------------------------------------
DESCRIBE sellers;

CREATE TABLE dim_sellers (
    seller_id VARCHAR(32) NOT NULL,
    seller_zip_code_prefix VARCHAR(10),
    seller_city VARCHAR(100),
    seller_state CHAR(2),

    PRIMARY KEY (seller_id)
);

INSERT INTO dim_sellers (
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
)
SELECT
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
FROM sellers;

-- Check: row count
SELECT COUNT(*) AS total_sellers
FROM dim_sellers;


-- ---------------------------------------------------------------------
-- 2.4 dim_orders (linked to dim_customers)
-- ---------------------------------------------------------------------
DESCRIBE orders;

CREATE TABLE dim_orders (
    order_id VARCHAR(32) NOT NULL,
    customer_id VARCHAR(32) NOT NULL,
    order_status VARCHAR(20),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME,

    PRIMARY KEY (order_id),

    CONSTRAINT fk_dim_orders_customer
        FOREIGN KEY (customer_id)
        REFERENCES dim_customers(customer_id)
);

INSERT INTO dim_orders (
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
)
SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM orders;

-- Check: row count
SELECT COUNT(*) AS total_orders
FROM dim_orders;


/* =====================================================================
   3. FACT TABLES
   ===================================================================== */

-- ---------------------------------------------------------------------
-- 3.1 fact_order_items (one row per item in an order)
-- ---------------------------------------------------------------------
DESCRIBE order_items;

CREATE TABLE fact_order_items (
    order_id VARCHAR(32) NOT NULL,
    order_item_id INT NOT NULL,
    product_id VARCHAR(32) NOT NULL,
    seller_id VARCHAR(32) NOT NULL,
    shipping_limit_date DATETIME,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2),

    PRIMARY KEY (order_id, order_item_id),

    CONSTRAINT fk_items_order
        FOREIGN KEY (order_id)
        REFERENCES dim_orders(order_id),

    CONSTRAINT fk_items_product
        FOREIGN KEY (product_id)
        REFERENCES dim_products(product_id),

    CONSTRAINT fk_items_seller
        FOREIGN KEY (seller_id)
        REFERENCES dim_sellers(seller_id)
);

INSERT INTO fact_order_items (
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
)
SELECT
    order_id,
    order_item_id,
    product_id,
    seller_id,
    STR_TO_DATE(shipping_limit_date, '%Y-%m-%d %H:%i:%s'),
    price,
    freight_value
FROM order_items;

-- Check: row count
SELECT COUNT(*) AS total_order_items
FROM fact_order_items;


-- ---------------------------------------------------------------------
-- 3.2 fact_payments (one row per payment of an order)
-- ---------------------------------------------------------------------
DESCRIBE payments;

CREATE TABLE fact_payments (
    order_id VARCHAR(32) NOT NULL,
    payment_sequential INT NOT NULL,
    payment_type VARCHAR(30),
    payment_installments INT,
    payment_value DECIMAL(10,2),

    PRIMARY KEY (order_id, payment_sequential),

    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id)
        REFERENCES dim_orders(order_id)
);

INSERT INTO fact_payments (
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
)
SELECT
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
FROM payments;

-- Check: row count
SELECT COUNT(*) AS total_payments
FROM fact_payments;


-- ---------------------------------------------------------------------
-- 3.3 fact_reviews (one row per review of an order)
-- ---------------------------------------------------------------------
DESCRIBE reviews;

CREATE TABLE fact_reviews (
    review_id VARCHAR(32) NOT NULL,
    order_id VARCHAR(32) NOT NULL,
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME,

    PRIMARY KEY (review_id, order_id),

    CONSTRAINT fk_reviews_order
        FOREIGN KEY (order_id)
        REFERENCES dim_orders(order_id)
);

INSERT INTO fact_reviews (
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
)
SELECT
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    STR_TO_DATE(review_creation_date, '%Y-%m-%d %H:%i:%s'),
    STR_TO_DATE(review_answer_timestamp, '%Y-%m-%d %H:%i:%s')
FROM reviews;


/* =====================================================================
   4. INVESTIGATE AND CORRECT INVALID REVIEW DATES
   ===================================================================== */

-- Look at the raw date values
SELECT
    review_id,
    order_id,
    review_creation_date,
    review_answer_timestamp
FROM reviews
LIMIT 10;

-- Find rows whose dates do not start with YYYY-MM-DD
SELECT
    review_id,
    order_id,
    review_creation_date,
    review_answer_timestamp
FROM reviews
WHERE
    (review_creation_date IS NOT NULL
     AND review_creation_date NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}')
    OR
    (review_answer_timestamp IS NOT NULL
     AND review_answer_timestamp NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}')
LIMIT 20;

-- Inspect the problem row
SELECT *
FROM reviews
WHERE review_id = '636b237e87574ba29654deaba9eb9797';

-- Count how many rows have invalid dates
SELECT
    COUNT(*) AS total_rows,
    SUM(
        review_creation_date NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
    ) AS invalid_creation_dates,
    SUM(
        review_answer_timestamp NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
    ) AS invalid_answer_dates
FROM reviews;

-- Correct the problem row in the source table
SET SQL_SAFE_UPDATES = 1;

UPDATE reviews
SET
    review_creation_date = '2017-03-04 00:00:00',
    review_answer_timestamp = '2017-03-09 22:01:37'
WHERE review_id = '636b237e87574ba29654deaba9eb9797'
  AND order_id = 'd7361a834a2dd8db2f6f133ce291ab6b';

-- Confirm the correction
SELECT
    review_id,
    review_creation_date,
    review_answer_timestamp
FROM reviews
WHERE review_id = '636b237e87574ba29654deaba9eb9797';

-- Check fact_reviews for NULL dates after the conversion
SELECT
    COUNT(*) AS total_rows,
    SUM(review_creation_date IS NULL) AS null_creation_dates,
    SUM(review_answer_timestamp IS NULL) AS null_answer_dates
FROM fact_reviews;

SELECT COUNT(*) FROM fact_reviews;


/* =====================================================================
   5. VALIDATE THE FINISHED MODEL
   ===================================================================== */

-- ---------------------------------------------------------------------
-- 5.1 Primary keys: rows, unique keys and NULL keys in each table
-- ---------------------------------------------------------------------

-- 1. DIM_CUSTOMERS
SELECT
    'dim_customers' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_keys,
    SUM(customer_id IS NULL) AS null_keys
FROM dim_customers

UNION ALL

-- 2. DIM_PRODUCTS
SELECT
    'dim_products',
    COUNT(*),
    COUNT(DISTINCT product_id),
    SUM(product_id IS NULL)
FROM dim_products

UNION ALL

-- 3. DIM_SELLERS
SELECT
    'dim_sellers',
    COUNT(*),
    COUNT(DISTINCT seller_id),
    SUM(seller_id IS NULL)
FROM dim_sellers

UNION ALL

-- 4. DIM_ORDERS
SELECT
    'dim_orders',
    COUNT(*),
    COUNT(DISTINCT order_id),
    SUM(order_id IS NULL)
FROM dim_orders

UNION ALL

-- 5. FACT_ORDER_ITEMS
SELECT
    'fact_order_items',
    COUNT(*),
    COUNT(DISTINCT order_id, order_item_id),
    SUM(order_id IS NULL OR order_item_id IS NULL)
FROM fact_order_items

UNION ALL

-- 6. FACT_PAYMENTS
SELECT
    'fact_payments',
    COUNT(*),
    COUNT(DISTINCT order_id, payment_sequential),
    SUM(order_id IS NULL OR payment_sequential IS NULL)
FROM fact_payments

UNION ALL

-- 7. FACT_REVIEWS
SELECT
    'fact_reviews',
    COUNT(*),
    COUNT(DISTINCT review_id, order_id),
    SUM(review_id IS NULL OR order_id IS NULL)
FROM fact_reviews;


-- ---------------------------------------------------------------------
-- 5.2 Relationships: every foreign key should find its parent (expect 0)
-- ---------------------------------------------------------------------
SELECT
    'Orders -> Customers' AS relationship_name,
    COUNT(*) AS unmatched_records
FROM dim_orders o
LEFT JOIN dim_customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT
    'Order Items -> Orders',
    COUNT(*)
FROM fact_order_items i
LEFT JOIN dim_orders o
    ON i.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'Order Items -> Products',
    COUNT(*)
FROM fact_order_items i
LEFT JOIN dim_products p
    ON i.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT
    'Order Items -> Sellers',
    COUNT(*)
FROM fact_order_items i
LEFT JOIN dim_sellers s
    ON i.seller_id = s.seller_id
WHERE s.seller_id IS NULL

UNION ALL

SELECT
    'Payments -> Orders',
    COUNT(*)
FROM fact_payments p
LEFT JOIN dim_orders o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'Reviews -> Orders',
    COUNT(*)
FROM fact_reviews r
LEFT JOIN dim_orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;


-- ---------------------------------------------------------------------
-- 5.3 Row counts: source table vs model table (should match)
-- ---------------------------------------------------------------------
SELECT 'customers' AS source_table,
       (SELECT COUNT(*) FROM customers) AS source_rows,
       (SELECT COUNT(*) FROM dim_customers) AS destination_rows

UNION ALL

SELECT 'products',
       (SELECT COUNT(*) FROM products),
       (SELECT COUNT(*) FROM dim_products)

UNION ALL

SELECT 'sellers',
       (SELECT COUNT(*) FROM sellers),
       (SELECT COUNT(*) FROM dim_sellers)

UNION ALL

SELECT 'orders',
       (SELECT COUNT(*) FROM orders),
       (SELECT COUNT(*) FROM dim_orders)

UNION ALL

SELECT 'order_items',
       (SELECT COUNT(*) FROM order_items),
       (SELECT COUNT(*) FROM fact_order_items)

UNION ALL

SELECT 'payments',
       (SELECT COUNT(*) FROM payments),
       (SELECT COUNT(*) FROM fact_payments)

UNION ALL

SELECT 'reviews',
       (SELECT COUNT(*) FROM reviews),
       (SELECT COUNT(*) FROM fact_reviews);


-- ---------------------------------------------------------------------
-- 5.4 Totals: source vs model (revenue, freight, payments, review scores)
-- ---------------------------------------------------------------------

-- Order items: records, item revenue and freight
SELECT
    'Source order_items' AS table_name,
    COUNT(*) AS total_records,
    ROUND(SUM(price), 2) AS item_revenue,
    ROUND(SUM(freight_value), 2) AS total_freight
FROM order_items

UNION ALL

SELECT
    'fact_order_items',
    COUNT(*),
    ROUND(SUM(price), 2),
    ROUND(SUM(freight_value), 2)
FROM fact_order_items;

-- Payments: records and total payment value
SELECT
    'Source payments' AS table_name,
    COUNT(*) AS total_records,
    ROUND(SUM(payment_value), 2) AS total_payment_value
FROM payments

UNION ALL

SELECT
    'fact_payments',
    COUNT(*),
    ROUND(SUM(payment_value), 2)
FROM fact_payments;

-- Reviews: records and average score
SELECT
    'Source reviews' AS table_name,
    COUNT(*) AS total_reviews,
    ROUND(AVG(review_score), 2) AS average_score
FROM reviews

UNION ALL

SELECT
    'fact_reviews',
    COUNT(*),
    ROUND(AVG(review_score), 2)
FROM fact_reviews;


-- ---------------------------------------------------------------------
-- 5.5 Constraints: list the primary and foreign keys created
-- ---------------------------------------------------------------------
SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    CONSTRAINT_TYPE
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = DATABASE()
AND TABLE_NAME IN (
    'dim_customers',
    'dim_products',
    'dim_sellers',
    'dim_orders',
    'fact_order_items',
    'fact_payments',
    'fact_reviews'
)
ORDER BY TABLE_NAME, CONSTRAINT_TYPE;
