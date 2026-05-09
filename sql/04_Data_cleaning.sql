-- =======================================================
-- RFM Customer Segmentation Project
-- File: 04_data_cleaning.sql
-- Description: To Filter and clean raw data
--              and create a new rfm_clean_data table
-- =======================================================

-- ============================================
-- SECTION 1: Preview what we're working with
-- before cleaning — understand the raw join
-- Purpose: See how all 4 tables connect
--          before we filter anything
-- ============================================
SELECT
    c.customer_unique_id,
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp,
    p.payment_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_payments p
    ON o.order_id = p.order_id
LIMIT 20;


-- ============================================
-- SECTION 2: Check how many rows we lose
-- after applying our cleaning filters
-- Purpose: Understand the impact of cleaning
--          before actually creating the table
-- ============================================

-- Total raw joined rows
SELECT COUNT(*) AS raw_joined_rows
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_payments p
    ON o.order_id = p.order_id;

-- Rows after cleaning filters applied
SELECT COUNT(*) AS clean_rows_after_filter
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_payments p
    ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp IS NOT NULL
  AND p.payment_value IS NOT NULL
  AND p.payment_value > 0;


-- ============================================
-- SECTION 3: Create the clean working table
-- Purpose: This is our single source of
--          truth for all RFM calculations
-- ============================================
CREATE TABLE rfm_clean_data AS
SELECT
    c.customer_unique_id,
    o.order_id,
    o.order_purchase_timestamp,
    SUM(p.payment_value) AS order_revenue
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_payments p
    ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp IS NOT NULL
  AND p.payment_value IS NOT NULL
  AND p.payment_value > 0
GROUP BY
    c.customer_unique_id,
    o.order_id,
    o.order_purchase_timestamp;
	
-- ============================================
-- SECTION 4: Verify the clean table
-- Purpose: Confirm the table was created
--          correctly with expected structure
-- ============================================

-- Check Row count
SELECT COUNT(*) AS total_clean_rows
FROM rfm_clean_data;

-- Preview first 10 rows
SELECT *
FROM rfm_clean_data
LIMIT 10;

-- Confirm no nulls exist in clean table
SELECT
    COUNT(*) FILTER (WHERE customer_unique_id IS NULL)
                            AS null_customers,
    COUNT(*) FILTER (WHERE order_purchase_timestamp IS NULL)
                            AS null_dates,
    COUNT(*) FILTER (WHERE order_revenue IS NULL)
                            AS null_revenue,
    COUNT(*) FILTER (WHERE order_revenue <= 0)
                            AS zero_or_negative_revenue
FROM rfm_clean_data;


-- ============================================
-- SECTION 5: Final clean data summary
-- Purpose: Document what our clean dataset
--          looks like — this goes inside
--          findings_notes.txt and report
-- ============================================
SELECT
    COUNT(*) AS total_clean_orders,
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    ROUND(MIN(order_revenue), 2)    AS min_order_value,
    ROUND(MAX(order_revenue), 2)    AS max_order_value,
    ROUND(AVG(order_revenue), 2)    AS avg_order_value,
    ROUND(SUM(order_revenue), 2)    AS total_revenue,
    MIN(order_purchase_timestamp)   AS earliest_order,
    MAX(order_purchase_timestamp)   AS latest_order
FROM rfm_clean_data;
--------------------------------------------------------