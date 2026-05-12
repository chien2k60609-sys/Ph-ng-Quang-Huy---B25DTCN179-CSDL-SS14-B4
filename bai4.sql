
USE RikkeiClinicDB;

DELIMITER //

CREATE PROCEDURE PayHospitalFeeSafe(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2),
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_balance DECIMAL(18,2);

    -- Bắt lỗi hệ thống
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;

        SET p_message = 'Loi: He thong gap su co';
    END;

    START TRANSACTION;

    -- Lấy số dư ví
    SELECT balance
    INTO v_balance
    FROM Wallets
    WHERE patient_id = p_patient_id;

    -- Kiểm tra số tiền âm hoặc bằng 0
    IF p_amount <= 0 THEN

        ROLLBACK;

        SET p_message = 'Loi: So tien thanh toan phai lon hon 0';

    -- Kiểm tra đủ số dư hay không
    ELSEIF v_balance < p_amount THEN

        ROLLBACK;

        SET p_message = 'Loi: So du vi khong du';

    ELSE

        -- Trừ tiền ví
        UPDATE Wallets
        SET balance = balance - p_amount
        WHERE patient_id = p_patient_id;

        -- Giảm công nợ
        UPDATE Patient_Invoices
        SET total_due = total_due - p_amount
        WHERE patient_id = p_patient_id;

        COMMIT;

        SET p_message = 'Thanh toan thanh cong';

    END IF;

END //

DELIMITER ;
