-- 주별 신규 가입 유저 수와 복귀 유저 수 (14일 초과 공백 후 접속)
WITH gaps AS (
  SELECT user_id,
         `date`,
         DATEDIFF(`date`, LAG(`date`) OVER (PARTITION BY user_id ORDER BY `date`)) AS days_since_prev
  FROM daily_activity
),
returning_weekly AS (
  SELECT DATE_SUB(`date`, INTERVAL WEEKDAY(`date`) DAY) AS week_start,
         COUNT(DISTINCT user_id) AS returning_users
  FROM gaps
  WHERE days_since_prev > 14
  GROUP BY week_start
),
new_weekly AS (
  SELECT DATE_SUB(signup_date, INTERVAL WEEKDAY(signup_date) DAY) AS week_start,
         COUNT(*) AS new_users
  FROM users
  WHERE signup_date >= '2026-07-01'
  GROUP BY week_start
)
SELECT n.week_start,
       n.new_users,
       COALESCE(r.returning_users, 0) AS returning_users
FROM new_weekly n
LEFT JOIN returning_weekly r ON r.week_start = n.week_start
ORDER BY n.week_start;