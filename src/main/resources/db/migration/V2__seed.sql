-- Local demo data only. Passwords: student123 and admin123
INSERT INTO exam (title, duration_seconds) VALUES ('Backend Fundamentals', 1800);

INSERT INTO question (exam_id, position, body, options, correct_option)
SELECT 1, n, 'Sample question ' || n, '["A", "B", "C", "D"]'::jsonb, n % 4
FROM generate_series(1, 50) AS n;

INSERT INTO app_user (username, password_hash, role)
VALUES ('admin', '$2b$10$SuxxiSnsvvC2HPUzNuAmyugmhzZRAUgva/UnFWwwOIUXQbCQPH1o6', 'ADMIN');

-- 5000 students for load testing
INSERT INTO app_user (username, password_hash, role)
SELECT 'student' || n, '$2b$10$82KxCL67kkbppmRk0Tud9ewqHnqE4RXnx2yCidSsP0vYaEvOxP0jS', 'STUDENT'
FROM generate_series(1, 5000) AS n;
