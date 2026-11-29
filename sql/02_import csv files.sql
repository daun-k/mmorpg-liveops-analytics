-- CSV 파일 불러오기
USE aurelion;

TRUNCATE TABLE users;
TRUNCATE TABLE daily_activity;
TRUNCATE TABLE payments;
TRUNCATE TABLE funnel_events;

LOAD DATA LOCAL INFILE '../data/users.csv'
INTO TABLE users
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(user_id, signup_date, country, platform, device_id);

LOAD DATA LOCAL INFILE '../data/daily_activity.csv'
INTO TABLE daily_activity
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE '../data/payments.csv'
INTO TABLE payments
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE '../data/funnel_events.csv'
INTO TABLE funnel_events
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 데이터 검증: 테이블별 행 수 확인 (기대값: 34000 / 269204 / 2787 / 18498)
SELECT 'users' AS t, COUNT(*) AS n FROM users
UNION ALL SELECT 'daily_activity', COUNT(*) FROM daily_activity
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'funnel_events', COUNT(*) FROM funnel_events;