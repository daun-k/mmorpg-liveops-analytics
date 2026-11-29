-- 데이터베이스 생성
CREATE DATABASE aurelion DEFAULT CHARACTER SET utf8mb4;
USE aurelion;


-- 테이블 생성
CREATE TABLE users (
  user_id INT PRIMARY KEY,
  signup_date DATE,
  country VARCHAR(10),
  platform VARCHAR(10),
  device_id VARCHAR(20),
  INDEX idx_signup (signup_date),
  INDEX idx_device (device_id)
);

CREATE TABLE daily_activity (
  user_id INT,
  `date` DATE,
  sessions INT,
  playtime_min DECIMAL(6,1),
  level INT,
  gold_earned INT,
  items_acquired INT,
  PRIMARY KEY (user_id, `date`),
  INDEX idx_date (`date`)
);

CREATE TABLE payments (
  user_id INT,
  paid_at DATETIME,
  amount_krw INT,
  INDEX idx_user (user_id),
  INDEX idx_paid_at (paid_at)
);

CREATE TABLE funnel_events (
  user_id INT,
  event VARCHAR(30),
  event_time DATETIME,
  PRIMARY KEY (user_id, event),
  INDEX idx_event_time (event_time)
);