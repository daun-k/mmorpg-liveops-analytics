-- DAU: 일별 접속 유저 수

SELECT `date`,
	COUNT(user_id) AS dau
FROM daily_activity
GROUP BY `date`
ORDER BY `date`;