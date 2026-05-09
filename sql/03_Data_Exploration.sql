
-- ============================================
-- RFM Customer Segmentation Project
-- File: 03_data_exploration.sql
-- Description: Lets Explore and Understand the dataset before any analysis or cleaning
-- ============================================


-- ============================================
-- SECTION 1: Row counts across all tables
-- Purpose: to Confirm data loaded correctly
--       and understand dataset size
-- ============================================
SELECT 'customers'     AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL
SELECT 'orders'        AS table_name, COUNT(*) AS total_rows FROM orders
UNION ALL
SELECT 'order_items'   AS table_name, COUNT(*) AS total_rows FROM order_items
UNION ALL
SELECT 'order_payments'AS table_name, COUNT(*) AS total_rows FROM order_payments;


-- ============================================
-- SECTION 2: Date range of orders
-- Purpose: Understand the time period our analysis covers
-- ============================================
SELECT
    MIN(order_purchase_timestamp)  AS earliest_order,
    MAX(order_purchase_timestamp)  AS latest_order,
    COUNT(DISTINCT DATE_TRUNC('month', order_purchase_timestamp)) AS total_months_of_data
FROM orders;


-- ============================================
-- SECTION 3: Order status breakdown
-- Purpose: Understand how many orders are
--          delivered vs cancelled vs other
--          We will only use delivered orders
--          for RFM...
-- ============================================
SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS percentage
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- ============================================
-- SECTION 4: Null value check
-- Purpose: Identify missing data per column, so we know what to clean
-- ============================================
SELECT
    'order_purchase_timestamp' AS column_name,
    COUNT(*) FILTER (WHERE order_purchase_timestamp IS NULL) AS null_count
FROM orders

UNION ALL
SELECT
    'order_approved_at',
    COUNT(*) FILTER (WHERE order_approved_at IS NULL)
FROM orders

UNION ALL
SELECT
    'order_delivered_carrier_date',
    COUNT(*) FILTER (WHERE order_delivered_carrier_date IS NULL)
FROM orders

UNION ALL
SELECT
    'order_delivered_customer_date',
    COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL)
FROM orders;


-- ============================================
-- SECTION 5: Revenue overview
-- Purpose: Understand payment scale in this dataset
-- ============================================
SELECT
    ROUND(SUM(payment_value), 2)    AS total_revenue,
    ROUND(AVG(payment_value), 2)    AS avg_order_value,
    ROUND(MIN(payment_value), 2)    AS min_order_value,
    ROUND(MAX(payment_value), 2)    AS max_order_value,
    COUNT(DISTINCT order_id)        AS total_orders
FROM order_payments;


-- ============================================
-- SECTION 6: Payment type breakdown
-- Purpose: Understand how customers pay
-- ============================================
SELECT
    payment_type,
    COUNT(*) AS total_transactions,
    ROUND(SUM(payment_value), 2) AS total_revenue,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS percentage
FROM order_payments
GROUP BY payment_type
ORDER BY total_transactions DESC;


-- ============================================
-- SECTION 7: Customer uniqueness check
-- Purpose: Understand difference between
--          customer_id and customer_unique_id
--          This matters for RFM accuracy
-- ============================================
SELECT
    COUNT(customer_id) AS total_customer_rows,
    COUNT(DISTINCT customer_id) AS unique_customer_ids,
    COUNT(DISTINCT customer_unique_id) AS unique_actual_customers
FROM customers;


-- ============================================
-- SECTION 8: Orders per customer distribution
-- Purpose: Understand purchase frequency
--          before we calculate it in RFM
-- ============================================
SELECT
    order_count,
    COUNT(*) AS number_of_customers
FROM (
	    SELECT
	        c.customer_unique_id,
	        COUNT(o.order_id) AS order_count
	    FROM customers c
	    JOIN orders o
	        ON c.customer_id = o.customer_id
	    WHERE o.order_status = 'delivered'
	    GROUP BY c.customer_unique_id
) AS customer_orders
GROUP BY order_count
ORDER BY order_count;

-- ============================================
-- SECTION 9: Duplicate order ID check
-- Purpose: Ensure no order appears twice
--          which would affects RFM numbers
-- ============================================
SELECT
    order_id,
    COUNT(*) AS occurrences
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;
------------------------------------------------