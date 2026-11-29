-- WAU: 주(월요일 시작)별 접속 유저 수

SELECT DATE_SUB(`date`, INTERVAL WEEKDAY(`date`) DAY) AS week_start,
	COUNT(DISTINCT user_id) AS wau
FROM daily_activity
GROUP BY week_start
ORDER BY week_start;