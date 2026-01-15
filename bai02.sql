-- Tạo CSDL
DROP DATABASE IF EXISTS store_management;
CREATE DATABASE store_management;
USE store_management;

-- Tạo bảng products
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    stock INT NOT NULL CHECK (stock >= 0),
    price DECIMAL(10,2) NOT NULL
);

-- Tạo bảng orders
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Thêm dữ liệu mẫu
INSERT INTO products (product_name, stock, price) VALUES
('Laptop', 10, 1500.00),
('Chuột không dây', 20, 25.00);

-- Tạo Stored Procedure xử lý đặt hàng
DELIMITER $$

CREATE PROCEDURE place_order (
    IN p_product_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE current_stock INT;

    START TRANSACTION;

    -- Lấy số lượng tồn kho
    SELECT stock
    INTO current_stock
    FROM products
    WHERE product_id = p_product_id
    FOR UPDATE;

    -- Kiểm tra tồn kho
    IF current_stock < p_quantity THEN
        ROLLBACK;
    ELSE
        -- Thêm đơn hàng
        INSERT INTO orders (product_id, quantity)
        VALUES (p_product_id, p_quantity);

        -- Giảm tồn kho
        UPDATE products
        SET stock = stock - p_quantity
        WHERE product_id = p_product_id;

        COMMIT;
    END IF;

END$$

DELIMITER ;

-- Gọi Stored Procedure (ví dụ mua 3 Laptop)
CALL place_order(1, 3);

-- Kiểm tra kết quả
SELECT * FROM products;
SELECT * FROM orders;

