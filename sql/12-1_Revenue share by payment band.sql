WITH user_payments AS (
    -- 1. 유저별 총 결제금액 집계
    SELECT 
        user_id,
        SUM(amount_krw) AS total_amount
    FROM payments
    GROUP BY user_id
),
ranked_users AS (
    -- 2. 결제 금액 기준 백분위(Percentile) 산정
    SELECT 
        user_id,
        total_amount,
        PERCENT_RANK() OVER (ORDER BY total_amount DESC) AS pct_rank
    FROM user_payments
)
-- 3. 누적이 아닌 '해당 구간 전용' 유저 수, 비중, 최소 금액, 매출 비중 계산
SELECT 
    'Top 0% ~ 1%' AS percentile_group,
    COUNT(CASE WHEN pct_rank <= 0.01 THEN user_id END) AS user_count,
    ROUND(COUNT(CASE WHEN pct_rank <= 0.01 THEN user_id END) * 100.0 / NULLIF(COUNT(*), 0), 2) AS user_share_pct,
    MIN(CASE WHEN pct_rank <= 0.01 THEN total_amount END) AS min_amount_cutoff,
    ROUND(SUM(CASE WHEN pct_rank <= 0.01 THEN total_amount ELSE 0 END) * 100.0 / NULLIF(SUM(total_amount), 0), 2) AS revenue_share_pct
FROM ranked_users

UNION ALL
SELECT 
    'Top 1% ~ 3%' AS percentile_group,
    COUNT(CASE WHEN pct_rank > 0.01 AND pct_rank <= 0.03 THEN user_id END) AS user_count,
    ROUND(COUNT(CASE WHEN pct_rank > 0.01 AND pct_rank <= 0.03 THEN user_id END) * 100.0 / NULLIF(COUNT(*), 0), 2) AS user_share_pct,
    MIN(CASE WHEN pct_rank > 0.01 AND pct_rank <= 0.03 THEN total_amount END) AS min_amount_cutoff,
    ROUND(SUM(CASE WHEN pct_rank > 0.01 AND pct_rank <= 0.03 THEN total_amount ELSE 0 END) * 100.0 / NULLIF(SUM(total_amount), 0), 2) AS revenue_share_pct
FROM ranked_users

UNION ALL
SELECT 
    'Top 3% ~ 5%' AS percentile_group,
    COUNT(CASE WHEN pct_rank > 0.03 AND pct_rank <= 0.05 THEN user_id END) AS user_count,
    ROUND(COUNT(CASE WHEN pct_rank > 0.03 AND pct_rank <= 0.05 THEN user_id END) * 100.0 / NULLIF(COUNT(*), 0), 2) AS user_share_pct,
    MIN(CASE WHEN pct_rank > 0.03 AND pct_rank <= 0.05 THEN total_amount END) AS min_amount_cutoff,
    ROUND(SUM(CASE WHEN pct_rank > 0.03 AND pct_rank <= 0.05 THEN total_amount ELSE 0 END) * 100.0 / NULLIF(SUM(total_amount), 0), 2) AS revenue_share_pct
FROM ranked_users

UNION ALL
SELECT 
    'Top 5% ~ 10%' AS percentile_group,
    COUNT(CASE WHEN pct_rank > 0.05 AND pct_rank <= 0.10 THEN user_id END) AS user_count,
    ROUND(COUNT(CASE WHEN pct_rank > 0.05 AND pct_rank <= 0.10 THEN user_id END) * 100.0 / NULLIF(COUNT(*), 0), 2) AS user_share_pct,
    MIN(CASE WHEN pct_rank > 0.05 AND pct_rank <= 0.10 THEN total_amount END) AS min_amount_cutoff,
    ROUND(SUM(CASE WHEN pct_rank > 0.05 AND pct_rank <= 0.10 THEN total_amount ELSE 0 END) * 100.0 / NULLIF(SUM(total_amount), 0), 2) AS revenue_share_pct
FROM ranked_users

UNION ALL
SELECT 
    'Top 10% ~ 20%' AS percentile_group,
    COUNT(CASE WHEN pct_rank > 0.10 AND pct_rank <= 0.20 THEN user_id END) AS user_count,
    ROUND(COUNT(CASE WHEN pct_rank > 0.10 AND pct_rank <= 0.20 THEN user_id END) * 100.0 / NULLIF(COUNT(*), 0), 2) AS user_share_pct,
    MIN(CASE WHEN pct_rank > 0.10 AND pct_rank <= 0.20 THEN total_amount END) AS min_amount_cutoff,
    ROUND(SUM(CASE WHEN pct_rank > 0.10 AND pct_rank <= 0.20 THEN total_amount ELSE 0 END) * 100.0 / NULLIF(SUM(total_amount), 0), 2) AS revenue_share_pct
FROM ranked_users

UNION ALL
SELECT 
    'Top 20% ~ 30%' AS percentile_group,
    COUNT(CASE WHEN pct_rank > 0.20 AND pct_rank <= 0.30 THEN user_id END) AS user_count,
    ROUND(COUNT(CASE WHEN pct_rank > 0.20 AND pct_rank <= 0.30 THEN user_id END) * 100.0 / NULLIF(COUNT(*), 0), 2) AS user_share_pct,
    MIN(CASE WHEN pct_rank > 0.20 AND pct_rank <= 0.30 THEN total_amount END) AS min_amount_cutoff,
    ROUND(SUM(CASE WHEN pct_rank > 0.20 AND pct_rank <= 0.30 THEN total_amount ELSE 0 END) * 100.0 / NULLIF(SUM(total_amount), 0), 2) AS revenue_share_pct
FROM ranked_users

UNION ALL
SELECT 
    'Top 30% ~ 40%' AS percentile_group,
    COUNT(CASE WHEN pct_rank > 0.30 AND pct_rank <= 0.40 THEN user_id END) AS user_count,
    ROUND(COUNT(CASE WHEN pct_rank > 0.30 AND pct_rank <= 0.40 THEN user_id END) * 100.0 / NULLIF(COUNT(*), 0), 2) AS user_share_pct,
    MIN(CASE WHEN pct_rank > 0.30 AND pct_rank <= 0.40 THEN total_amount END) AS min_amount_cutoff,
    ROUND(SUM(CASE WHEN pct_rank > 0.30 AND pct_rank <= 0.40 THEN total_amount ELSE 0 END) * 100.0 / NULLIF(SUM(total_amount), 0), 2) AS revenue_share_pct
FROM ranked_users

UNION ALL
SELECT 
    'Top 40% ~ 50%' AS percentile_group,
    COUNT(CASE WHEN pct_rank > 0.40 AND pct_rank <= 0.50 THEN user_id END) AS user_count,
    ROUND(COUNT(CASE WHEN pct_rank > 0.40 AND pct_rank <= 0.50 THEN user_id END) * 100.0 / NULLIF(COUNT(*), 0), 2) AS user_share_pct,
    MIN(CASE WHEN pct_rank > 0.40 AND pct_rank <= 0.50 THEN total_amount END) AS min_amount_cutoff,
    ROUND(SUM(CASE WHEN pct_rank > 0.40 AND pct_rank <= 0.50 THEN total_amount ELSE 0 END) * 100.0 / NULLIF(SUM(total_amount), 0), 2) AS revenue_share_pct
FROM ranked_users

UNION ALL
SELECT 
    'Top 50% ~ 60%' AS percentile_group,
    COUNT(CASE WHEN pct_rank > 0.50 AND pct_rank <= 0.60 THEN user_id END) AS user_count,
    ROUND(COUNT(CASE WHEN pct_rank > 0.50 AND pct_rank <= 0.60 THEN user_id END) * 100.0 / NULLIF(COUNT(*), 0), 2) AS user_share_pct,
    MIN(CASE WHEN pct_rank > 0.50 AND pct_rank <= 0.60 THEN total_amount END) AS min_amount_cutoff,
    ROUND(SUM(CASE WHEN pct_rank > 0.50 AND pct_rank <= 0.60 THEN total_amount ELSE 0 END) * 100.0 / NULLIF(SUM(total_amount), 0), 2) AS revenue_share_pct
FROM ranked_users

UNION ALL
SELECT 
    'Top 60% ~ 70%' AS percentile_group,
    COUNT(CASE WHEN pct_rank > 0.60 AND pct_rank <= 0.70 THEN user_id END) AS user_count,
    ROUND(COUNT(CASE WHEN pct_rank > 0.60 AND pct_rank <= 0.70 THEN user_id END) * 100.0 / NULLIF(COUNT(*), 0), 2) AS user_share_pct,
    MIN(CASE WHEN pct_rank > 0.60 AND pct_rank <= 0.70 THEN total_amount END) AS min_amount_cutoff,
    ROUND(SUM(CASE WHEN pct_rank > 0.60 AND pct_rank <= 0.70 THEN total_amount ELSE 0 END) * 100.0 / NULLIF(SUM(total_amount), 0), 2) AS revenue_share_pct
FROM ranked_users

UNION ALL
SELECT 
    'Top 70% ~ 80%' AS percentile_group,
    COUNT(CASE WHEN pct_rank > 0.70 AND pct_rank <= 0.80 THEN user_id END) AS user_count,
    ROUND(COUNT(CASE WHEN pct_rank > 0.70 AND pct_rank <= 0.80 THEN user_id END) * 100.0 / NULLIF(COUNT(*), 0), 2) AS user_share_pct,
    MIN(CASE WHEN pct_rank > 0.70 AND pct_rank <= 0.80 THEN total_amount END) AS min_amount_cutoff,
    ROUND(SUM(CASE WHEN pct_rank > 0.70 AND pct_rank <= 0.80 THEN total_amount ELSE 0 END) * 100.0 / NULLIF(SUM(total_amount), 0), 2) AS revenue_share_pct
FROM ranked_users

UNION ALL
SELECT 
    'Top 80% ~ 90%' AS percentile_group,
    COUNT(CASE WHEN pct_rank > 0.80 AND pct_rank <= 0.90 THEN user_id END) AS user_count,
    ROUND(COUNT(CASE WHEN pct_rank > 0.80 AND pct_rank <= 0.90 THEN user_id END) * 100.0 / NULLIF(COUNT(*), 0), 2) AS user_share_pct,
    MIN(CASE WHEN pct_rank > 0.80 AND pct_rank <= 0.90 THEN total_amount END) AS min_amount_cutoff,
    ROUND(SUM(CASE WHEN pct_rank > 0.80 AND pct_rank <= 0.90 THEN total_amount ELSE 0 END) * 100.0 / NULLIF(SUM(total_amount), 0), 2) AS revenue_share_pct
FROM ranked_users

UNION ALL
SELECT 
    'Top 90% ~ 100%' AS percentile_group,
    COUNT(CASE WHEN pct_rank > 0.90 THEN user_id END) AS user_count,
    ROUND(COUNT(CASE WHEN pct_rank > 0.90 THEN user_id END) * 100.0 / NULLIF(COUNT(*), 0), 2) AS user_share_pct,
    MIN(CASE WHEN pct_rank > 0.90 THEN total_amount END) AS min_amount_cutoff,
    ROUND(SUM(CASE WHEN pct_rank > 0.90 THEN total_amount ELSE 0 END) * 100.0 / NULLIF(SUM(total_amount), 0), 2) AS revenue_share_pct
FROM ranked_users;