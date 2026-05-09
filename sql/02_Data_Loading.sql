-- ============================================
-- RFM Customer Segmentation Project
-- File: 02_data_loading.sql
-- ============================================


-- ============================================
-- BLOCK 1 of 4: Load Customers
-- Expected: 99,441 rows
-- ============================================
COPY customers (
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
)
FROM 'C:/rfm_data/olist_customers_dataset.csv'
DELIMITER ','
CSV HEADER;

-- Verify 
SELECT COUNT(*) AS customers_loaded FROM customers;
-- Expected op: 99,441


-- ============================================
-- BLOCK 2 of 4: Load Orders
-- Expected: 99,441 rows
-- ============================================
COPY orders (
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
)
FROM 'C:/rfm_data/olist_orders_dataset.csv'
DELIMITER ','
CSV HEADER;

-- Verify 
SELECT COUNT(*) AS orders_loaded FROM orders;
-- Expected op: 99,441


-- ============================================
-- BLOCK 3 of 4: Load Order Items
-- Expected: 112,650 rows
-- ============================================
COPY order_items (
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
)
FROM 'C:/rfm_data/olist_order_items_dataset.csv'
DELIMITER ','
CSV HEADER;

-- Verify
SELECT COUNT(*) AS order_items_loaded FROM order_items;
-- Expected: 112,650


-- ============================================
-- BLOCK 4 of 4: Load Order Payments
-- Expected: 103,886 rows
-- ============================================
COPY order_payments (
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
)
FROM 'C:/rfm_data/olist_order_payments_dataset.csv'
DELIMITER ','
CSV HEADER;

-- Verify
SELECT COUNT(*) AS order_payments_loaded FROM order_payments;
-- Expected: 103,886

-- Check Entire Dataset
SELECT * FROM customers;
------------------------------------------------------------