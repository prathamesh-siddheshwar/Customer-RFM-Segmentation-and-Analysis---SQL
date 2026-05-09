-- ============================================
-- RFM Customer Segmentation Project
-- File: 06_rfm_segments_view.sql
-- Description: Assigns business segment labels
--              to every customer based on their
--              RFM scores using CASE WHEN logic
-- Author: Prathamesh Siddheshwar
--
-- Segments defined (10 total):
-- { Champions, Loyal Customers, Potential
--   Loyalists, New Customers, At Risk,
--   Needs Attention, About to Sleep,
--   Lost, High Value At Risk, Promising }
-- ============================================


-- ============================================
-- STEP 1: CREATE THE SEGMENTS VIEW
-- Drop first to allow safe reruns
-- ============================================
DROP VIEW IF EXISTS rfm_segments;

CREATE VIEW rfm_segments AS
SELECT
    customer_unique_id,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    rfm_composite_score,

    -- ----------------------------------------
    -- Segment assignment using CASE WHEN
    -- ----------------------------------------
    CASE
        -- Best customers on all 3 dimensions
        WHEN r_score = 5
         AND f_score = 5
         AND m_score = 5
            THEN 'Champions'

        -- Buy regularly and recently
        WHEN r_score >= 4
         AND f_score >= 4
            THEN 'Loyal Customers'

        -- High spenders going quiet — urgent
        WHEN m_score = 5
         AND r_score <= 2
            THEN 'High Value At Risk'

        -- Used to buy often, now disappeared
        WHEN r_score <= 2
         AND f_score >= 3
            THEN 'At Risk'

        -- Bought very recently, only once
        WHEN r_score = 5
         AND f_score = 1
            THEN 'New Customers'

        -- Recent but low frequency
        WHEN r_score = 4
         AND f_score = 1
            THEN 'Promising'

        -- Recent, moderate frequency
        WHEN r_score >= 4
         AND f_score <= 2
            THEN 'Potential Loyalists'

        -- Middle of the road, starting to slip
        WHEN r_score = 3
         AND f_score = 3
            THEN 'Needs Attention'

        -- Low engagement across all dimensions
        WHEN r_score <= 2
         AND f_score <= 2
         AND m_score <= 2
            THEN 'About to Sleep'

        -- Bought long ago, never returned
        WHEN r_score = 1
         AND f_score = 1
            THEN 'Lost'

        -- All remaining customers
        ELSE 'Casual Customers'

    END AS segment

FROM rfm_scores;


-- ============================================
-- STEP 2: VERIFICATION QUERIES
-- ============================================

-- 1) Quick preview
--    Confirm segment column is populated
SELECT *
FROM rfm_segments;

-- 2) Segment distribution
--    How many customers fall in each segment?
SELECT
    segment,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER(), 2) AS pct_of_customers
FROM rfm_segments
GROUP BY segment
ORDER BY customer_count DESC;


-- 3) Revenue and avg spend per segment
--    Which segments drive the most revenue?
--    Which are highest value per customer?
SELECT
    segment,
    COUNT(*) AS customer_count,
    ROUND(SUM(monetary), 2) AS total_revenue,
    ROUND(AVG(monetary), 2) AS avg_spend,
    ROUND(SUM(monetary) * 100.0 /
        SUM(SUM(monetary)) OVER(), 2) AS pct_of_revenue
FROM rfm_segments
GROUP BY segment
ORDER BY total_revenue DESC;
