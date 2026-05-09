-- ============================================
-- RFM Customer Segmentation Project
-- File: 07_business_analysis.sql
-- Description: Business insight queries
--              answering key stakeholder
--              questions using rfm_segments
-- Author: Prathamesh Siddheshwar
-- ============================================
-- ============================================
-- QUERY 1: Full segment summary
-- Business question: How is our customer
-- base distributed and what revenue does
-- each segment contribute?
-- ============================================
SELECT
    segment,
    COUNT(*)                            AS customer_count,
    ROUND(COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER(), 2)        AS pct_of_customers,
    ROUND(SUM(monetary), 2)             AS total_revenue,
    ROUND(SUM(monetary) * 100.0 /
        SUM(SUM(monetary)) OVER(), 2)   AS pct_of_revenue,
    ROUND(AVG(monetary), 2)             AS avg_spend_per_customer,
    ROUND(AVG(recency_days), 0)         AS avg_days_since_purchase,
    ROUND(AVG(frequency), 1)            AS avg_orders_per_customer
FROM rfm_segments
GROUP BY segment
ORDER BY total_revenue DESC;


-- ============================================
-- QUERY 2: Revenue at risk
-- Business question: How much revenue is
-- held by customers who are disengaging?
-- This quantifies the urgency of retention
-- ============================================
SELECT
    -- At risk segments grouped together
    CASE
        WHEN segment IN ('High Value At Risk', 'At Risk')
            THEN 'Immediate Risk'
        WHEN segment IN ('About to Sleep', 'Needs Attention')
            THEN 'Moderate Risk'
        WHEN segment = 'Lost'
            THEN 'Already Lost'
        ELSE 'Healthy'
    END                                 AS risk_category,

    COUNT(*)                            AS customer_count,
    ROUND(SUM(monetary), 2)             AS revenue_at_risk,
    ROUND(SUM(monetary) * 100.0 /
        SUM(SUM(monetary)) OVER(), 2)   AS pct_of_total_revenue,
    ROUND(AVG(monetary), 2)             AS avg_spend_per_customer

FROM rfm_segments
GROUP BY risk_category
ORDER BY revenue_at_risk DESC;


-- ============================================
-- QUERY 3: Champions vs Lost comparison
-- Business question: How different are our
-- best and worst customers across all
-- RFM dimensions?
-- ============================================
SELECT
    segment,
    COUNT(*)                    AS customer_count,
    ROUND(AVG(recency_days), 0)         AS avg_recency_days,
    ROUND(MIN(recency_days), 0)         AS min_recency_days,
    ROUND(MAX(recency_days), 0)         AS max_recency_days,
    ROUND(AVG(frequency), 1)            AS avg_orders,
    ROUND(AVG(monetary), 2)             AS avg_spend,
    ROUND(MIN(monetary), 2)             AS min_spend,
    ROUND(MAX(monetary), 2)             AS max_spend,
    ROUND(AVG(rfm_composite_score), 2)  AS avg_rfm_score
FROM rfm_segments
WHERE segment IN ('Champions', 'Lost',
                  'Loyal Customers', 'High Value At Risk')
GROUP BY segment
ORDER BY avg_spend DESC;


-- ============================================
-- QUERY 4: Segment engagement overview
-- Business question: Which segments are
-- most recently active and most frequently
-- purchasing — where should we focus
-- engagement campaigns?
-- ============================================
SELECT
    segment,
    COUNT(*)                            AS customers,
    ROUND(AVG(recency_days), 0)         AS avg_days_since_purchase,
    ROUND(AVG(frequency), 1)            AS avg_orders,
    ROUND(AVG(monetary), 2)             AS avg_spend,

    -- Engagement label based on recency
    CASE
        WHEN AVG(recency_days) <= 60
            THEN 'Highly Active'
        WHEN AVG(recency_days) <= 180
            THEN 'Moderately Active'
        WHEN AVG(recency_days) <= 365
            THEN 'Low Activity'
        ELSE 'Inactive'
    END                                 AS engagement_level

FROM rfm_segments
GROUP BY segment
ORDER BY avg_days_since_purchase ASC;

-- ============================================
-- QUERY 5: Top 10 valuable customers
-- Business question: Who are our highest
-- spending individual customers and which
-- segment do they belong to?
-- ============================================
SELECT
    s.customer_unique_id,
    s.segment,
    ROUND(s.monetary, 2)            AS total_spent,
    s.frequency                     AS total_orders,
    s.recency_days,
    s.rfm_composite_score,

    -- Rank every customer by spend
    RANK() OVER (ORDER BY s.monetary DESC) AS spend_rank,
    -- Join to clean data to find
    -- when this customer first ordered
    MIN(r.order_purchase_timestamp)::DATE
                                    AS first_order_date

FROM rfm_segments s
JOIN rfm_clean_data r
    ON s.customer_unique_id = r.customer_unique_id

GROUP BY
    s.customer_unique_id,
    s.segment,
    s.monetary,
    s.frequency,
    s.recency_days,
    s.rfm_composite_score

ORDER BY s.monetary DESC
LIMIT 10;


-- ============================================
-- QUERY 6: Segments above average spend
-- Business question: Which segments have
-- above average spending customers?
-- ============================================
SELECT
    segment,
    COUNT(*)                        AS customer_count,
    ROUND(AVG(monetary), 2)         AS avg_spend,
    ROUND(
        AVG(monetary) -
        (SELECT AVG(monetary) FROM rfm_segments), 2) AS above_avg_by,
    ROUND(AVG(recency_days), 0)     AS avg_recency_days

FROM rfm_segments
GROUP BY segment

HAVING AVG(monetary) >
    (SELECT AVG(monetary) FROM rfm_segments)

ORDER BY avg_spend DESC;
