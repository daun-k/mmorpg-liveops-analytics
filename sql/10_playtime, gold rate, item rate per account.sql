-- 유저별 1행: 플레이타임, 골드·아이템 획득률, 일별 변동성, first_dungeon 달성까지 걸린 시간
-- cv: coefficient of variation(변동계수) = 표준편차 / 평균
-- hours_tutorial_to_dungeon: first_dungeon 이벤트가 있는 신규 가입 유저만 계산, 나머지는 NULL
WITH steps AS (
  SELECT user_id,
         MAX(CASE WHEN event = 'tutorial_complete' THEN event_time END) AS t_tutorial,
         MAX(CASE WHEN event = 'first_dungeon'     THEN event_time END) AS t_dungeon
  FROM funnel_events
  GROUP BY user_id
)
SELECT a.user_id,
       COUNT(*)                                                  AS active_days,
       ROUND(AVG(a.playtime_min), 1)                             AS avg_playtime_min,
       ROUND(SUM(a.gold_earned) / (SUM(a.playtime_min) / 60))    AS gold_per_hour,
       ROUND(SUM(a.items_acquired) / (SUM(a.playtime_min) / 60), 1) AS items_per_hour,
       ROUND(STDDEV_POP(a.playtime_min) / NULLIF(AVG(a.playtime_min), 0), 2) AS playtime_cv,
       ROUND(STDDEV_POP(a.gold_earned) / NULLIF(AVG(a.gold_earned), 0), 2)       AS gold_cv,
       ROUND(STDDEV_POP(a.items_acquired) / NULLIF(AVG(a.items_acquired), 0), 2) AS item_cv,
       ROUND(TIMESTAMPDIFF(MINUTE, s.t_tutorial, s.t_dungeon) / 60, 1)           AS hours_tutorial_to_dungeon
FROM daily_activity a
LEFT JOIN steps s ON s.user_id = a.user_id
GROUP BY a.user_id, s.t_tutorial, s.t_dungeon;