use RikkeiClinic_SS14_BT01_DB;

DROP PROCEDURE IF EXISTS TransferBed;

DELIMITER //

CREATE PROCEDURE TransferBed(IN p_patient_id INT, IN p_new_bed_id INT)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi hệ thống: Quy trình chuyển giường thất bại, đã khôi phục trạng thái cũ.';
    END;

    -- Bắt đầu một khối giao dịch an toàn
    START TRANSACTION;

    -- Thao tác 1: Giải phóng giường cũ của bệnh nhân (Đặt trạng thái về trống)
    UPDATE Beds 
    SET patient_id = NULL 
    WHERE patient_id = p_patient_id;

    -- Thao tác 2: Gán bệnh nhân vào giường bệnh mới
    UPDATE Beds 
    SET patient_id = p_patient_id 
    WHERE bed_id = p_new_bed_id;

    -- Nếu cả hai thao tác đều thành công, chốt ghi nhận vào hệ thống
    COMMIT;
END //

DELIMITER ;

SELECT * FROM Beds;

CALL TransferBed(1, 201);

SELECT * FROM Beds;