-- ============================================
-- RFM Customer Segmentation Project
-- File: 05_rfm_calculation.sql
-- Description: Calculate RFM values and
--              scores for every customer
-- Author: Prathamesh Siddheshwar
-- ============================================

-- Logic:
-- CTE 1 (rfm_raw)    → raw R, F, M per customer
-- CTE 2 (rfm_scored) → convert to 1-5 scores
-- Final SELECT        → composite score output
--
-- Reference date (latest order date in dataset): 2018-08-29
-- 
--
-- Known dataset characteristic:
-- ~97% of customers placed only 1 order
-- f_score has limited diversity
-- Recency and Monetary are primary drivers
-- ============================================

-- ============================================
-- PREVIEW BEFORE CALCULATION
-- Purpose: See what rfm_clean_data looks like
--          per customer before aggregating
--          Confirms our base data is correct
-- ============================================
SELECT
    customer_unique_id,
    COUNT(order_id) AS total_orders,
    MAX(order_purchase_timestamp) AS last_order_date,
    SUM(order_revenue) AS total_spent
FROM rfm_clean_data
GROUP BY customer_unique_id
LIMIT 10;

-- --------------------------------------------
DROP TABLE IF EXISTS rfm_scores;

-- ============================================
-- MAIN RFM CALCULATION
-- Built using 2 chained CTEs
-- ============================================
-- --------------------------------------------
-- CTE 1: rfm_raw
-- Purpose: Calculate the actual R, F, M
--          values per customer
-- Recency  = days since last purchase
-- Frequency = total number of orders
-- Monetary  = total amount spent
-- --------------------------------------------
-- --------------------------------------------
-- CTE 2: rfm_scored
-- Purpose: Score each R, F, M value 1 to 5
--          using NTILE(5) window function

-- NTILE(5) splits all customers into
-- 5 equal buckets ranked by the value
-- --------------------------------------------
-- --------------------------------------------
-- FINAL SELECT
-- Purpose: Combine scores into one table
--          Add composite RFM score
--          This becomes the new 
--          rfm_scores table
-- --------------------------------------------
-- --------------------------------------------

CREATE TABLE rfm_scores AS

WITH rfm_raw AS (
    SELECT
        customer_unique_id,
        ('2018-08-29'::DATE - MAX(order_purchase_timestamp)::DATE) AS recency_days,
        COUNT(order_id) AS frequency,
        ROUND(SUM(order_revenue), 2) AS monetary
    FROM rfm_clean_data
    GROUP BY customer_unique_id
),

rfm_scored AS (
    SELECT
        customer_unique_id,
        recency_days,
        frequency,
        monetary,
        NTILE(5) OVER (
            ORDER BY recency_days DESC
        ) AS r_score,
        NTILE(5) OVER (
            ORDER BY frequency ASC
        ) AS f_score,
        NTILE(5) OVER (
            ORDER BY monetary ASC
        ) AS m_score
    FROM rfm_raw
)

SELECT
    customer_unique_id,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    ROUND(
        (r_score + f_score + m_score) / 3.0, 1)AS rfm_composite_score
		
FROM rfm_scored
ORDER BY rfm_composite_score DESC;

-- ===========================================
-- VERIFY RFM SCORES TABLE
-- Purpose: Confirm table created correctly
-- ============================================

-- 1) Row count — should match unique customers
--    Expected output: 93,357

SELECT COUNT(*) AS total_customers_scored
FROM rfm_scores;

-- 2) score range check
--    Expected output: all scores 1-5, recency 0-695
SELECT
	MIN(r_score)                AS min_r,
	MAX(r_score)                AS max_r,
	MIN(f_score)                AS min_f,
	MAX(f_score)                AS max_f,
	MIN(m_score)                AS min_m,
	MAX(m_score)                AS max_m,
	MIN(recency_days)           AS min_recency,
	MAX(recency_days)           AS max_recency,
	MIN(rfm_composite_score)    AS min_composite,
	MAX(rfm_composite_score)    AS max_composite

FROM rfm_scores;

-- 3) Top 20 customers — Champions
--    Should have high scores across all dimensions

SELECT *
FROM rfm_scores
ORDER BY rfm_composite_score DESC
LIMIT 20;

-- 4) Bottom 20 customers — Lost
--    Should have low scores across all dimensions

SELECT *
FROM rfm_scores
ORDER BY rfm_composite_score ASC
LIMIT 20;

-- 5) Monetary score distribution
--    Each bucket should have approximately equal amount of customers
--    with clearly separated spend ranges
SELECT
    m_score,
    COUNT(*)                    AS customer_count,
    ROUND(MIN(monetary), 2)     AS min_spend,
    ROUND(MAX(monetary), 2)     AS max_spend,
    ROUND(AVG(monetary), 2)     AS avg_spend
FROM rfm_scores
GROUP BY m_score
ORDER BY m_score;

-- 6) Frequency distribution check
--    Shows why f_score has limited discrimination
--    approx 97 percent of customers have frequency = 1
SELECT
    frequency,
    COUNT(*)                    AS customer_count,
    ROUND(COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER(), 2) AS percentage
FROM rfm_scores
GROUP BY frequency
ORDER BY frequency;

