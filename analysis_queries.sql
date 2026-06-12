-- ============================================================
-- Competitor Analysis Dashboard — SQL Queries
-- Market: India / LATAM Social Platforms
-- ============================================================

-- 1. Market share by MAU — latest month (India)
SELECT
    platform,
    ROUND(SUM(mau_millions), 2)                                AS total_mau,
    ROUND(
        100.0 * SUM(mau_millions) / SUM(SUM(mau_millions)) OVER (),
    2)                                                         AS market_share_pct
FROM competitor_metrics
WHERE month = (SELECT MAX(month) FROM competitor_metrics)
  AND region = 'India'
GROUP BY platform
ORDER BY total_mau DESC;


-- 2. MAU growth rate MoM — all platforms (window function)
WITH monthly_mau AS (
    SELECT platform, month, SUM(mau_millions) AS total_mau
    FROM competitor_metrics
    WHERE region = 'India'
    GROUP BY platform, month
),
with_lag AS (
    SELECT *,
        LAG(total_mau) OVER (PARTITION BY platform ORDER BY month) AS prev_mau
    FROM monthly_mau
)
SELECT
    platform, month, total_mau,
    ROUND(100.0 * (total_mau - prev_mau) / NULLIF(prev_mau, 0), 2) AS mom_growth_pct
FROM with_lag
WHERE prev_mau IS NOT NULL
ORDER BY month DESC, mom_growth_pct DESC;


-- 3. Engagement vs session duration — competitive positioning
SELECT
    platform,
    ROUND(AVG(avg_engagement_rate_pct), 2)      AS avg_engagement_pct,
    ROUND(AVG(avg_session_duration_min), 1)     AS avg_session_min,
    ROUND(AVG(user_satisfaction_score), 2)      AS avg_satisfaction,
    ROUND(AVG(ad_revenue_usd_m), 2)             AS avg_monthly_revenue_usd_m
FROM competitor_metrics
WHERE month >= '2024-01'
GROUP BY platform
ORDER BY avg_engagement_pct DESC;


-- 4. Regional MAU breakdown — India vs LATAM
SELECT
    platform,
    region,
    ROUND(AVG(mau_millions), 2)                 AS avg_mau,
    ROUND(AVG(avg_engagement_rate_pct), 2)      AS avg_engagement
FROM competitor_metrics
WHERE month >= '2024-06'
GROUP BY platform, region
ORDER BY platform, avg_mau DESC;


-- 5. Top 3 growing platforms per region (window function)
WITH growth_calc AS (
    SELECT
        platform, region,
        MIN(mau_millions) AS mau_start,
        MAX(mau_millions) AS mau_end,
        ROUND(100.0 * (MAX(mau_millions) - MIN(mau_millions)) / MIN(mau_millions), 2) AS growth_pct,
        RANK() OVER (PARTITION BY region ORDER BY
            100.0 * (MAX(mau_millions) - MIN(mau_millions)) / MIN(mau_millions) DESC
        ) AS growth_rank
    FROM competitor_metrics
    GROUP BY platform, region
)
SELECT platform, region, mau_start, mau_end, growth_pct
FROM growth_calc
WHERE growth_rank <= 3
ORDER BY region, growth_rank;


-- 6. Creator fund investment vs engagement correlation
SELECT
    platform,
    ROUND(AVG(creator_fund_usd_m), 2)           AS avg_creator_fund,
    ROUND(AVG(avg_engagement_rate_pct), 2)      AS avg_engagement,
    ROUND(AVG(content_uploads_daily_k), 1)      AS avg_daily_uploads_k
FROM competitor_metrics
WHERE creator_fund_usd_m > 0
GROUP BY platform
ORDER BY avg_engagement DESC;


-- 7. Feature gap analysis — platforms missing key features
-- (Used with feature_matrix table)
SELECT
    platform,
    (1 - short_video)    AS missing_short_video,
    (1 - creator_fund)   AS missing_creator_fund,
    (1 - ar_filters)     AS missing_ar_filters,
    (1 - shopping_tab)   AS missing_shopping,
    (1 - live_streaming) AS missing_live,
    (1 - regional_lang)  AS missing_regional_lang,
    (6 - (short_video + creator_fund + ar_filters + shopping_tab + live_streaming + regional_lang))
                         AS feature_gap_score
FROM feature_matrix
ORDER BY feature_gap_score DESC;


-- 8. Revenue per MAU — monetisation efficiency
SELECT
    c.platform,
    ROUND(AVG(c.ad_revenue_usd_m), 2)           AS avg_monthly_rev_usd_m,
    ROUND(AVG(c.mau_millions), 2)               AS avg_mau_m,
    ROUND(AVG(c.ad_revenue_usd_m) / NULLIF(AVG(c.mau_millions), 0), 4) AS rev_per_mau_usd
FROM competitor_metrics c
WHERE c.month >= '2024-01'
GROUP BY c.platform
ORDER BY rev_per_mau_usd DESC;
