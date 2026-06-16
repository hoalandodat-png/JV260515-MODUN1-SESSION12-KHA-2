
CREATE DATABASE MY;

CREATE SCHEMA IF NOT EXISTS myiudat;

-- Yêu cầu 1: Tạo bảng products (Sản phẩm)
CREATE TABLE products (
                          product_id SERIAL PRIMARY KEY,
                          name VARCHAR(50),
                          stock INT
);

-- Yêu cầu 2: Tạo bảng sales (Đơn bán hàng)
CREATE TABLE sales (
                       sale_id SERIAL PRIMARY KEY,
                       product_id INT REFERENCES products(product_id),
                       quantity INT
);

-- Bơm một ít dữ liệu mẫu để lát nữa test
INSERT INTO products (name, stock) VALUES
                                       ('Bàn phím cơ', 10),
                                       ('Chuột Gaming', 5);

-- Yêu cầu 3.1: Viết Hàm kiểm tra tồn kho
CREATE OR REPLACE FUNCTION check_stock_before_sale()
    RETURNS TRIGGER AS $$
DECLARE
    ton_kho_hien_tai INT;
BEGIN
    -- Lấy số lượng tồn kho hiện tại của sản phẩm đang được mua nhét vào biến ton_kho_hien_tai
    SELECT stock INTO ton_kho_hien_tai
    FROM products
    WHERE product_id = NEW.product_id;

    -- Kiểm tra: Nếu số lượng mua lớn hơn tồn kho thì báo lỗi ngay lập tức
    IF NEW.quantity > ton_kho_hien_tai THEN
        RAISE EXCEPTION '🚨 Lỗi: Không đủ hàng! Kho chỉ còn %, nhưng bạn muốn mua %', ton_kho_hien_tai, NEW.quantity;
    END IF;

    -- Nếu qua được bước kiểm tra trên (đủ hàng), cho phép thao tác INSERT được đi tiếp
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Yêu cầu 3.2: Khai báo TRIGGER BEFORE INSERT gắn vào bảng sales
CREATE TRIGGER trg_check_stock
    BEFORE INSERT ON sales
    FOR EACH ROW
EXECUTE FUNCTION check_stock_before_sale();

-- Lệnh này sẽ chạy thành công, dữ liệu được ghi vào bảng sales bình thường.
INSERT INTO sales (product_id, quantity) VALUES (1, 3);

-- Thử mua 20 con chuột Gaming (product_id = 2) trong khi kho chỉ có 5
INSERT INTO sales (product_id, quantity) VALUES (2, 20);