-- 주별 결제 전환율: 결제 유저 수 / 주간 접속 유저 수(WAU)
WITH WAU AS (
  SELECT DATE_SUB(`date`, INTERVAL WEEKDAY(`date`) DAY) AS week_start,
         user_id
  FROM daily_activity
  GROUP BY week_start, user_id
),
weekly_pay AS (
  SELECT DATE_SUB(DATE(paid_at), INTERVAL WEEKDAY(paid_at) DAY) AS week_start,
         user_id,
         SUM(amount_krw) AS paid_krw
  FROM payments
  GROUP BY week_start, user_id
)
SELECT w.week_start,
       COUNT(DISTINCT w.user_id)                                          AS WAU,
       COUNT(DISTINCT p.user_id)                                          AS payers,
       ROUND(100 * COUNT(DISTINCT p.user_id) / COUNT(DISTINCT w.user_id), 2) AS pay_conv_pct,
       COALESCE(SUM(p.paid_krw), 0)                                       AS revenue_krw,
       ROUND(SUM(p.paid_krw) / COUNT(DISTINCT w.user_id))                 AS arpu_krw,
       ROUND(SUM(p.paid_krw) / COUNT(DISTINCT p.user_id))                 AS arppu_krw
FROM WAU w
LEFT JOIN weekly_pay p
  ON p.week_start = w.week_start AND p.user_id = w.user_id
GROUP BY w.week_start
ORDER BY w.week_start;