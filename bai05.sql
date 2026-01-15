DROP DATABASE IF EXISTS social_network;
CREATE DATABASE social_network;
USE social_network;

CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    posts_count INT DEFAULT 0
);

CREATE TABLE posts (
    post_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

INSERT INTO users (username) VALUES
('an'),
('binh');

START TRANSACTION;

INSERT INTO posts (user_id, content)
VALUES (1, 'Bài viết đầu tiên của An');

UPDATE users
SET posts_count = posts_count + 1
WHERE user_id = 1;

COMMIT;

SELECT * FROM users;
SELECT * FROM posts;

START TRANSACTION;

INSERT INTO posts (user_id, content)
VALUES (999, 'Bài viết lỗi do user không tồn tại');

UPDATE users
SET posts_count = posts_count + 1
WHERE user_id = 999;

ROLLBACK;

SELECT * FROM users;
SELECT * FROM posts;
