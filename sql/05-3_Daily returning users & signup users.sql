-- 일별 신규 가입 유저 수와 복귀 유저 수 (14일 초과 공백 후 접속)
WITH gaps AS (
  SELECT user_id,
         `date`,
         DATEDIFF(`date`, LAG(`date`) OVER (PARTITION BY user_id ORDER BY `date`)) AS days_since_prev
  FROM daily_activity
),
returning_daily AS (
  SELECT `date`,
         COUNT(DISTINCT user_id) AS returning_users
  FROM gaps
  WHERE days_since_prev > 14
  GROUP BY `date`
),
new_daily AS (
  SELECT signup_date AS `date`,
         COUNT(*) AS new_users
  FROM users
  WHERE signup_date >= '2026-07-01'
  GROUP BY signup_date
)
SELECT d.`date`,
       COALESCE(n.new_users, 0)       AS new_users,
       COALESCE(r.returning_users, 0) AS returning_users
FROM (SELECT DISTINCT `date` FROM daily_activity) d
LEFT JOIN new_daily       n ON n.`date` = d.`date`
LEFT JOIN returning_daily r ON r.`date` = d.`date`
ORDER BY d.`date`;