-- Tạo CSDL
DROP DATABASE IF EXISTS bank_management;
CREATE DATABASE bank_management;
USE bank_management;

-- Tạo bảng accounts
CREATE TABLE accounts (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    account_name VARCHAR(100) NOT NULL,
    balance DECIMAL(10,2) NOT NULL CHECK (balance >= 0)
);

-- Thêm dữ liệu ban đầu
INSERT INTO accounts (account_name, balance) VALUES 
('Nguyễn Văn An', 1000.00),
('Trần Thị Bảy', 500.00);

-- Tạo Stored Procedure chuyển tiền
DELIMITER $$

CREATE PROCEDURE transfer_money (
    IN from_account INT,
    IN to_account INT,
    IN amount DECIMAL(10,2)
)
BEGIN
    DECLARE sender_balance DECIMAL(10,2);

    START TRANSACTION;

    SELECT balance
    INTO sender_balance
    FROM accounts
    WHERE account_id = from_account
    FOR UPDATE;

    IF sender_balance >= amount THEN
        UPDATE accounts
        SET balance = balance - amount
        WHERE account_id = from_account;

        UPDATE accounts
        SET balance = balance + amount
        WHERE account_id = to_account;

        COMMIT;
    ELSE
        ROLLBACK;
    END IF;
END$$

DELIMITER ;

-- Gọi Stored Procedure
CALL transfer_money(1, 2, 200.00);

-- Kiểm tra kết quả
SELECT * FROM accounts;
