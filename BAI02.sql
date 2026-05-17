CREATE DATABASE dtb_dateApp;
USE dtb_dateApp;

CREATE TABLE appointments (
    appointment_id      INT PRIMARY KEY AUTO_INCREMENT,
    patient_id          INT NOT NULL,
    doctor_id           INT NOT NULL,
    appointment_date    DATE NOT NULL,
    appointment_time    TIME NOT NULL,
    status              VARCHAR(20) NOT NULL DEFAULT 'Pending',
    notes               TEXT,
    created_at          DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    CHECK (status IN ('Pending', 'Confirmed', 'Completed', 'Cancelled', 'NoShow'))
);

INSERT INTO appointments (patient_id, doctor_id, appointment_date, appointment_time, status, notes) VALUES
(101, 5, '2026-05-15', '08:30:00', 'Completed', 'Khám răng tổng quát'),
(102, 3, '2026-05-16', '10:00:00', 'Completed', 'Khám nội khoa'),
(103, 7, '2026-05-18', '14:00:00', 'Pending', NULL),
(104, 2, '2026-05-19', '09:15:00', 'Pending', 'Bệnh nhân yêu cầu bác sĩ nữ'),
(105, 5, '2026-05-20', '11:30:00', 'Pending', 'Tái khám'),
(106, 4, '2026-05-21', '15:45:00', 'Confirmed', NULL),
(107, 1, '2026-05-17', '08:00:00', 'Cancelled', 'Bệnh nhân hoãn lịch');

DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF NEW.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Không được phép thay đổi trạng thái của lịch khám đã hoàn thành';
    END IF;
END//

DELIMITER ;

UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;

-- lí do sai là vì lệnh kiểm tra NEW là mới nhập chứ không phải là ko cho thay đổi, thya NEW thành OLD là xong. 
DROP TRIGGER PreventStatusRevert;

DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF OLD.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Không được phép thay đổi trạng thái của lịch khám đã hoàn thành';
    END IF;
END//

DELIMITER ;