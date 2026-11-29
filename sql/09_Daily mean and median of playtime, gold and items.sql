-- 일별 플레이타임, 골드, 아이템 획득량의 평균과 중앙값 (접속 유저·일 단위)
WITH ranked AS (
  SELECT `date`,
         playtime_min,
         gold_earned,
         items_acquired,
         ROW_NUMBER() OVER (PARTITION BY `date` ORDER BY playtime_min)   AS rn_play,
         ROW_NUMBER() OVER (PARTITION BY `date` ORDER BY gold_earned)    AS rn_gold,
         ROW_NUMBER() OVER (PARTITION BY `date` ORDER BY items_acquired) AS rn_item,
         COUNT(*)     OVER (PARTITION BY `date`)                         AS DAU
  FROM daily_activity
)
SELECT `date`,
       MAX(DAU) AS active_users,
       ROUND(AVG(playtime_min), 2)  AS avg_playtime_min,
       ROUND(AVG(CASE WHEN rn_play IN (FLOOR((DAU + 1) / 2), CEIL((DAU + 1) / 2)) THEN playtime_min END), 2) AS median_playtime_min,
       ROUND(AVG(gold_earned))      AS avg_gold,
       ROUND(AVG(CASE WHEN rn_gold IN (FLOOR((DAU + 1) / 2), CEIL((DAU + 1) / 2)) THEN gold_earned END))    AS median_gold,
       ROUND(AVG(items_acquired), 1) AS avg_items,
       ROUND(AVG(CASE WHEN rn_item IN (FLOOR((DAU + 1) / 2), CEIL((DAU + 1) / 2)) THEN items_acquired END), 1) AS median_items
FROM ranked
GROUP BY `date`
ORDER BY `date`;