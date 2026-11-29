-- 가입 주별 코호트 리텐션 (D1 / D3 / D7 / D14 / D30)
-- 코호트 전체가 n일 이상 관측된 경우에만 Dn 컬럼 집계 (미충족 시 NULL)
WITH obs AS (
  SELECT MAX(`date`) AS obs_end  -- 데이터 마지막 날짜
  FROM daily_activity
),
cohort AS (
  SELECT user_id,
         signup_date,
         DATE_SUB(signup_date, INTERVAL WEEKDAY(signup_date) DAY) AS cohort_week  -- 가입 주의 월요일
  FROM users
  WHERE signup_date >= '2026-07-01'
),
user_flags AS (
  -- 유저별 Dn 접속 여부 (0/1)
  SELECT c.user_id,
         c.cohort_week,
         c.signup_date,
         MAX(DATEDIFF(a.`date`, c.signup_date) = 1)  AS d1,
         MAX(DATEDIFF(a.`date`, c.signup_date) = 3)  AS d3,
         MAX(DATEDIFF(a.`date`, c.signup_date) = 7)  AS d7,
         MAX(DATEDIFF(a.`date`, c.signup_date) = 14) AS d14,
         MAX(DATEDIFF(a.`date`, c.signup_date) = 30) AS d30
  FROM cohort c
  LEFT JOIN daily_activity a
         ON a.user_id = c.user_id
        AND a.`date` >= c.signup_date
  GROUP BY c.user_id, c.cohort_week, c.signup_date
)
SELECT f.cohort_week,
       COUNT(*) AS cohort_size,
       CASE WHEN DATE_ADD(MAX(f.signup_date), INTERVAL 1  DAY) <= o.obs_end THEN ROUND(100 * SUM(f.d1)  / COUNT(*), 2) END AS d1_ret,
       CASE WHEN DATE_ADD(MAX(f.signup_date), INTERVAL 3  DAY) <= o.obs_end THEN ROUND(100 * SUM(f.d3)  / COUNT(*), 2) END AS d3_ret,
       CASE WHEN DATE_ADD(MAX(f.signup_date), INTERVAL 7  DAY) <= o.obs_end THEN ROUND(100 * SUM(f.d7)  / COUNT(*), 2) END AS d7_ret,
       CASE WHEN DATE_ADD(MAX(f.signup_date), INTERVAL 14 DAY) <= o.obs_end THEN ROUND(100 * SUM(f.d14) / COUNT(*), 2) END AS d14_ret,
       CASE WHEN DATE_ADD(MAX(f.signup_date), INTERVAL 30 DAY) <= o.obs_end THEN ROUND(100 * SUM(f.d30) / COUNT(*), 2) END AS d30_ret
FROM user_flags f
CROSS JOIN obs o
GROUP BY f.cohort_week, o.obs_end
ORDER BY f.cohort_week;