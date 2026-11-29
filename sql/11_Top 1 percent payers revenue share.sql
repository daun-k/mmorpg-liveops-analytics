WITH user_payments AS (
    SELECT 
        user_id,
        SUM(amount_krw) AS total_amount
    FROM payments
    GROUP BY user_id
),
ranked_users AS (
    SELECT 
        user_id,
        total_amount,
        PERCENT_RANK() OVER (ORDER BY total_amount DESC) AS pct_rank
    FROM user_payments
)
SELECT 
    COUNT(user_id) AS total_payer_count,
    SUM(total_amount) AS total_revenue,
    
    -- 상위 1% 유저 수 및 결제액 합계
    COUNT(CASE WHEN pct_rank <= 0.01 THEN user_id END) AS top_1_pct_user_count,
    SUM(CASE WHEN pct_rank <= 0.01 THEN total_amount ELSE 0 END) AS top_1_pct_revenue,
    
    -- 소수점 2자리까지 표시
    ROUND(
        SUM(CASE WHEN pct_rank <= 0.01 THEN total_amount ELSE 0.0 END) * 100.0 
        / NULLIF(SUM(total_amount), 0), 
        2
    ) AS top_1_pct_revenue_share_pct
FROM ranked_users;