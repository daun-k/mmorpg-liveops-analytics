-- 퍼널 병목 확인: 전체 신규 유저 기준
WITH new_users AS (
  SELECT user_id
  FROM users
  WHERE signup_date >= '2026-07-01'
),
step_counts AS (
  SELECT f.event,
         COUNT(DISTINCT f.user_id) AS users_cnt
  FROM funnel_events f
  INNER JOIN new_users n ON n.user_id = f.user_id
  WHERE f.event IN ('tutorial_complete', 'reach_lv10', 'first_dungeon', 'reach_lv30')
  GROUP BY f.event
),
ordered AS (
  SELECT event,
         users_cnt,
         CASE event
           WHEN 'tutorial_complete' THEN 1
           WHEN 'reach_lv10'        THEN 2
           WHEN 'first_dungeon'     THEN 3
           WHEN 'reach_lv30'        THEN 4
         END AS step_no
  FROM step_counts
)
SELECT step_no,
       event,
       users_cnt,
       ROUND(100 * users_cnt / (SELECT COUNT(*) FROM new_users), 2)       AS overall_conv_pct,
       ROUND(100 * users_cnt / LAG(users_cnt) OVER (ORDER BY step_no), 2) AS step_conv_pct
FROM ordered
ORDER BY step_no;