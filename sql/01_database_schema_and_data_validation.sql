/*
===============================================================
PROJECT: OLIST E-COMMERCE CUSTOMER INTELLIGENCE
DATABASE: olist_ecommerce
PURPOSE: Database Setup, Data Import & Validation
DBMS: MySQL
===============================================================

NOTE:
Replace the placeholder file paths with the actual local paths
to the CSV files before executing the import statements.

Example:
'C:/YOUR_PROJECT_PATH/data/olist_orders_dataset.csv'

This script preserves the original setup, exploration,
data-import, cleaning and validation queries.
*/


/* =============================================================
   SECTION 1: DATABASE SETUP AND INITIAL INSPECTION
   ============================================================= */

CREATE DATABASE olist_ecommerce;

SHOW DATABASES;

USE olist_ecommerce;

SHOW TABLES;

SELECT * FROM orders LIMIT 5;

DESCRIBE orders;

SELECT COUNT(*) FROM orders;

SELECT * FROM orders;

SHOW CREATE TABLE orders;


/* =============================================================
   SECTION 2: MYSQL LOCAL INFILE CONFIGURATION
   ============================================================= */

SHOW VARIABLES LIKE 'local_infile';

SET GLOBAL local_infile = 1;


/* =============================================================
   SECTION 3: INITIAL ORDERS TABLE RELOAD AND DATA IMPORT
   ============================================================= */

/*
TRUNCATE removes all existing records from the orders table.
Retained from the original workflow.
*/

TRUNCATE TABLE orders;

SHOW TABLES;


/* Initial Orders CSV Import */

LOAD DATA LOCAL INFILE
'C:/YOUR_PROJECT_PATH/data/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
);


/* Verify Orders Import */

SELECT COUNT(*) FROM orders;

SELECT * FROM orders LIMIT 5;

DESCRIBE orders;


/* =============================================================
   SECTION 4: ORDERS TIMESTAMP DATA TYPE INVESTIGATION
   ============================================================= */


/* Convert Timestamp Columns to DATETIME */

ALTER TABLE orders
MODIFY COLUMN order_purchase_timestamp DATETIME;

ALTER TABLE orders
MODIFY COLUMN order_approved_at DATETIME,
MODIFY COLUMN order_delivered_carrier_date DATETIME,
MODIFY COLUMN order_delivered_customer_date DATETIME,
MODIFY COLUMN order_estimated_delivery_date DATETIME;


/* Investigate Empty Timestamp Values */

SELECT
    COUNT(*) AS total_rows,
    SUM(order_approved_at = '') AS empty_approval_dates,
    SUM(order_delivered_carrier_date = '') AS empty_carrier_dates,
    SUM(order_delivered_customer_date = '') AS empty_delivery_dates
FROM orders;


/* Check Non-NULL Approval Dates */

SELECT COUNT(*)
FROM orders
WHERE order_approved_at IS NOT NULL;


/* Check NULL Approval Dates */

SELECT COUNT(*)
FROM orders
WHERE order_approved_at IS NULL;


/* =============================================================
   SECTION 5: ORDERS STAGING TABLE AND RELOAD EXPERIMENT
   ============================================================= */


/* Create Orders Staging Table */

CREATE TABLE orders_staging (
    order_id TEXT,
    customer_id TEXT,
    order_status TEXT,
    order_purchase_timestamp TEXT,
    order_approved_at TEXT,
    order_delivered_carrier_date TEXT,
    order_delivered_customer_date TEXT,
    order_estimated_delivery_date TEXT
);


/* Inspect Staging Table */

DESCRIBE orders_staging;


/* Change Orders Purchase Timestamp Back to TEXT */

ALTER TABLE orders
MODIFY COLUMN order_purchase_timestamp TEXT;


/*
Second Orders CSV Import
Retained from the original exploratory workflow.

IMPORTANT:
This is a second import into the existing orders table.
Do not execute both Orders imports sequentially unless
you intentionally want to reload or append the records.

The table must be cleared before a fresh reload.
*/


LOAD DATA LOCAL INFILE
'C:/YOUR_PROJECT_PATH/data/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
);


/* Convert Empty Timestamp Strings into NULL */

UPDATE orders
SET
    order_approved_at = NULLIF(order_approved_at, ''),
    order_delivered_carrier_date = NULLIF(order_delivered_carrier_date, ''),
    order_delivered_customer_date = NULLIF(order_delivered_customer_date, ''),
    order_estimated_delivery_date = NULLIF(order_estimated_delivery_date, '');


/* Disable Safe Update Mode */

SET SQL_SAFE_UPDATES = 0;


/* Inspect Orders Table */

DESCRIBE orders;


/* Verify Missing Timestamp Values */

SELECT
    COUNT(*) AS total_orders,
    SUM(order_approved_at IS NULL) AS missing_approved_dates,
    SUM(order_delivered_carrier_date IS NULL) AS missing_carrier_dates,
    SUM(order_delivered_customer_date IS NULL) AS missing_delivery_dates
FROM orders;


/* =============================================================
   SECTION 6: CUSTOMERS TABLE CREATION AND DATA IMPORT
   ============================================================= */


/* Create Customers Table */

CREATE TABLE customers (
    customer_id TEXT,
    customer_unique_id TEXT,
    customer_zip_code_prefix TEXT,
    customer_city TEXT,
    customer_state TEXT
);


/* Import Customers Data */

LOAD DATA LOCAL INFILE
'C:/YOUR_PROJECT_PATH/data/olist_customers_dataset.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
);


/* Verify Customers Import */

SELECT COUNT(*) FROM customers;


/* =============================================================
   SECTION 7: ORDER ITEMS TABLE CREATION AND DATA IMPORT
   ============================================================= */


/* Create Order Items Table */

CREATE TABLE order_items (
    order_id TEXT,
    order_item_id INT,
    product_id TEXT,
    seller_id TEXT,
    shipping_limit_date TEXT,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2)
);


/* Import Order Items Data */

LOAD DATA LOCAL INFILE
'C:/YOUR_PROJECT_PATH/data/olist_order_items_dataset.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
);


/* Verify Order Items Import */

SELECT COUNT(*) FROM order_items;


/* =============================================================
   SECTION 8: PAYMENTS TABLE CREATION AND DATA IMPORT
   ============================================================= */


/* Create Payments Table */

CREATE TABLE payments (
    order_id TEXT,
    payment_sequential INT,
    payment_type TEXT,
    payment_installments INT,
    payment_value DECIMAL(10,2)
);


/* Import Payments Data */

LOAD DATA LOCAL INFILE
'C:/YOUR_PROJECT_PATH/data/olist_order_payments_dataset.csv'
INTO TABLE payments
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
);


/* Verify Payments Import */

SELECT COUNT(*) FROM payments;


/* =============================================================
   SECTION 9: REVIEWS TABLE CREATION AND DATA IMPORT
   ============================================================= */


/* Create Reviews Table */

CREATE TABLE reviews (
    review_id TEXT,
    order_id TEXT,
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TEXT,
    review_answer_timestamp TEXT
);


/* Clear Existing Review Records Before Reload */

TRUNCATE TABLE reviews;


/* Import Reviews Data */

LOAD DATA LOCAL INFILE
'C:/YOUR_PROJECT_PATH/data/olist_order_reviews_dataset.csv'
INTO TABLE reviews
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
);


/* Inspect Import Warnings */

SHOW WARNINGS;


/* Investigate Specific Review Record */

SELECT *
FROM reviews
WHERE review_id = '1430053cd120f951ec234db3ded49571';


/* Verify Total Review Records */

SELECT COUNT(*) FROM reviews;


/* Compare Total and Unique Review IDs */

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT review_id) AS unique_reviews
FROM reviews;


/* =============================================================
   SECTION 10: PRODUCTS TABLE CREATION
   ============================================================= */


/* Create Products Table */

CREATE TABLE products (
    product_id TEXT,
    product_category_name TEXT,
    product_name_length INT,
    product_description_length INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT
);


/* =============================================================
   SECTION 11: SELLERS TABLE CREATION
   ============================================================= */


/* Create Sellers Table */

CREATE TABLE sellers (
    seller_id TEXT,
    seller_zip_code_prefix TEXT,
    seller_city TEXT,
    seller_state TEXT
);


/* =============================================================
   SECTION 12: PRODUCT CATEGORY TRANSLATION TABLE
   ============================================================= */


/* Create Product Category Translation Table */

CREATE TABLE product_category_translation (
    product_category_name TEXT,
    product_category_name_english TEXT
);


/* Inspect Available Tables */

SHOW TABLES;


/* =============================================================
   SECTION 13: PRODUCTS DATA IMPORT
   ============================================================= */


/* Import Products Data */

LOAD DATA LOCAL INFILE
'C:/YOUR_PROJECT_PATH/data/olist_products_dataset.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    product_id,
    product_category_name,
    product_name_length,
    product_description_length,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
);


/* =============================================================
   SECTION 14: SELLERS DATA IMPORT
   ============================================================= */


/* Import Sellers Data */

LOAD DATA LOCAL INFILE
'C:/YOUR_PROJECT_PATH/data/olist_sellers_dataset.csv'
INTO TABLE sellers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
);


/* =============================================================
   SECTION 15: PRODUCT CATEGORY TRANSLATION DATA IMPORT
   ============================================================= */


/* Import Product Category Translation Data */

LOAD DATA LOCAL INFILE
'C:/YOUR_PROJECT_PATH/data/product_category_name_translation.csv'
INTO TABLE product_category_translation
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    product_category_name,
    product_category_name_english
);


/* =============================================================
   SECTION 16: VERIFY REMAINING TABLE ROW COUNTS
   ============================================================= */

SELECT
    'products' AS table_name,
    COUNT(*) AS total_rows
FROM products

UNION ALL

SELECT
    'sellers',
    COUNT(*)
FROM sellers

UNION ALL

SELECT
    'product_category_translation',
    COUNT(*)
FROM product_category_translation;


/* =============================================================
   SECTION 17: CROSS-TABLE RELATIONSHIP VALIDATION
   ============================================================= */


/* 17.1 Orders and Customers - Sample Join */

SELECT
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
LIMIT 10;


/* 17.2 Orders Without Matching Customers */

SELECT COUNT(*) AS unmatched_orders
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


/* 17.3 Number of Items per Order */

SELECT
    order_id,
    COUNT(*) AS total_items
FROM order_items
GROUP BY order_id
ORDER BY total_items DESC
LIMIT 10;


/* 17.4 Order Items Without Matching Orders */

SELECT COUNT(*) AS unmatched_order_items
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;


/* 17.5 Orders with Multiple Payment Records */

SELECT
    order_id,
    COUNT(*) AS payment_records,
    SUM(payment_value) AS total_paid
FROM payments
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY payment_records DESC
LIMIT 10;


/* 17.6 Payments Without Matching Orders */

SELECT COUNT(*) AS unmatched_payments
FROM payments p
LEFT JOIN orders o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL;


/* 17.7 Order Items Without Matching Products */

SELECT COUNT(*) AS unmatched_products
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;


/* 17.8 Order Items Without Matching Sellers */

SELECT COUNT(*) AS unmatched_sellers
FROM order_items oi
LEFT JOIN sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;


/* 17.9 Products Without Category Translation */

SELECT
    COUNT(DISTINCT p.product_category_name) AS unmatched_categories

FROM products p

LEFT JOIN product_category_translation t
    ON p.product_category_name = t.product_category_name

WHERE p.product_category_name IS NOT NULL
  AND t.product_category_name IS NULL;


/* =============================================================
   END OF DATABASE SETUP AND VALIDATION
   ============================================================= */