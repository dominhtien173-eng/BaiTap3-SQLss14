-- =========================================
-- TẠO DATABASE
-- =========================================
DROP DATABASE IF EXISTS ClinicPharmacyDB;
CREATE DATABASE ClinicPharmacyDB;
USE ClinicPharmacyDB;

-- =========================================
-- TẠO BẢNG MEDICINES
-- =========================================
CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    medicine_name VARCHAR(100),
    stock_quantity INT,
    unit_price DECIMAL(10,2)
);

-- =========================================
-- TẠO BẢNG PATIENT_DEBTS
-- =========================================
CREATE TABLE Patient_Debts (
    patient_id INT PRIMARY KEY,
    patient_name VARCHAR(100),
    total_debt DECIMAL(12,2)
);

-- =========================================
-- DỮ LIỆU MẪU
-- =========================================
INSERT INTO Medicines VALUES
(1, 'Paracetamol', 50, 10000),
(2, 'Amoxicillin', 5, 20000),
(3, 'Vitamin C', 100, 5000);

INSERT INTO Patient_Debts VALUES
(101, 'Nguyen Van A', 0),
(102, 'Tran Thi B', 50000);

-- =========================================
-- XÓA PROCEDURE CŨ
-- =========================================
DROP PROCEDURE IF EXISTS DispenseMedicine;

-- =========================================
-- PROCEDURE KIỂM SOÁT GIAO DỊCH
-- =========================================
DELIMITER //

CREATE PROCEDURE DispenseMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(100)
)
BEGIN

    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;

        SET p_message = 'Loi giao dich';
    END;

    START TRANSACTION;

    -- Lấy tồn kho và đơn giá
    SELECT stock_quantity, unit_price
    INTO v_stock, v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    -- Kiểm tra tồn kho
    IF p_quantity > v_stock THEN

        ROLLBACK;

        SET p_message = 'Loi: So luong ton kho khong du';

    ELSE

        -- Trừ kho thuốc
        UPDATE Medicines
        SET stock_quantity = stock_quantity - p_quantity
        WHERE medicine_id = p_medicine_id;

        -- Cộng công nợ bệnh nhân
        UPDATE Patient_Debts
        SET total_debt = total_debt + (p_quantity * v_price)
        WHERE patient_id = p_patient_id;

        COMMIT;

        SET p_message = 'Da cap phat thanh cong';

    END IF;

END //

DELIMITER ;

-- =========================================
-- TEST 1: CẤP PHÁT HỢP LỆ
-- =========================================
CALL DispenseMedicine(101, 1, 5, @msg);

SELECT @msg;

SELECT * FROM Medicines;
SELECT * FROM Patient_Debts;

-- =========================================
-- TEST 2: VƯỢT QUÁ TỒN KHO
-- =========================================
CALL DispenseMedicine(101, 2, 10, @msg);

SELECT @msg;

SELECT * FROM Medicines;
SELECT * FROM Patient_Debts;