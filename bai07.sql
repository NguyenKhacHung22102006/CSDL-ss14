CREATE DATABASE IF NOT EXISTS social_network;
USE social_network;

CREATE TABLE IF NOT EXISTS users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    posts_count INT DEFAULT 0,
    following_count INT DEFAULT 0,
    followers_count INT DEFAULT 0
);

CREATE TABLE IF NOT EXISTS posts (
    post_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    likes_count INT DEFAULT 0,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE IF NOT EXISTS followers (
    follower_id INT NOT NULL,
    followed_id INT NOT NULL,
    PRIMARY KEY (follower_id, followed_id),
    FOREIGN KEY (follower_id) REFERENCES users(user_id),
    FOREIGN KEY (followed_id) REFERENCES users(user_id)
);

CREATE TABLE IF NOT EXISTS follow_log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    follower_id INT,
    followed_id INT,
    error_message VARCHAR(255),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO users (username) VALUES
('Alice'),
('Bob'),
('Charlie');

DELIMITER $$

CREATE PROCEDURE sp_follow_user (
    IN p_follower_id INT,
    IN p_followed_id INT
)
BEGIN
    DECLARE v_count INT DEFAULT 0;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_count
    FROM users
    WHERE user_id IN (p_follower_id, p_followed_id);

    IF v_count < 2 THEN
        INSERT INTO follow_log (follower_id, followed_id, error_message)
        VALUES (p_follower_id, p_followed_id, 'User does not exist');
        ROLLBACK;
    ELSEIF p_follower_id = p_followed_id THEN
        INSERT INTO follow_log (follower_id, followed_id, error_message)
        VALUES (p_follower_id, p_followed_id, 'Cannot follow yourself');
        ROLLBACK;
    ELSE
        SELECT COUNT(*) INTO v_count
        FROM followers
        WHERE follower_id = p_follower_id
          AND followed_id = p_followed_id;

        IF v_count > 0 THEN
            INSERT INTO follow_log (follower_id, followed_id, error_message)
            VALUES (p_follower_id, p_followed_id, 'Already followed');
            ROLLBACK;
        ELSE
            INSERT INTO followers (follower_id, followed_id)
            VALUES (p_follower_id, p_followed_id);

            UPDATE users
            SET following_count = following_count + 1
            WHERE user_id = p_follower_id;

            UPDATE users
            SET followers_count = followers_count + 1
            WHERE user_id = p_followed_id;

            COMMIT;
        END IF;
    END IF;
END$$

DELIMITER ;

CALL sp_follow_user(1, 2);
CALL sp_follow_user(1, 2);
CALL sp_follow_user(1, 1);
CALL sp_follow_user(1, 99);

SELECT * FROM users;
SELECT * FROM followers;
SELECT * FROM follow_log;
