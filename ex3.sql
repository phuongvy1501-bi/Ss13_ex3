USE RikkeiClinicDB;

-- 1. Tao bang luu lich su thay doi gia
CREATE TABLE IF NOT EXISTS Price_Changes_Log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_id INT NOT NULL,
    old_price DECIMAL(10, 2),
    new_price DECIMAL(10, 2),
    change_type VARCHAR(20),
    price_difference DECIMAL(10, 2),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_log_medicine FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id) ON DELETE CASCADE
);

-- 2. Tao Trigger kiem soat va ghi Log
DROP TRIGGER IF EXISTS trg_AfterMedicinePriceUpdate;

DELIMITER $$

CREATE TRIGGER trg_AfterMedicinePriceUpdate
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    -- Truong hop 1: Chan gia am hoac bang 0
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';

    -- Truong hop 2: Chi ghi log khi co su thay doi ve gia
    ELSEIF NEW.price <> OLD.price THEN
        -- Khai bao bien de tinh toan
        DECLARE diff DECIMAL(10, 2);
        DECLARE status_text VARCHAR(20);

        IF NEW.price > OLD.price THEN
            SET diff = NEW.price - OLD.price;
            SET status_text = 'TĂNG GIÁ';
        ELSE
            SET diff = OLD.price - NEW.price;
            SET status_text = 'GIẢM GIÁ';
        END IF;

        -- Insert du lieu vao bang Log
        INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, change_type, price_difference)
        VALUES (OLD.medicine_id, OLD.price, NEW.price, status_text, diff);

    END IF;
END $$

DELIMITER ;