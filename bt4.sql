
DROP TRIGGER IF EXISTS trg_NoDoubleBooking_Insert;
DROP TRIGGER IF EXISTS trg_NoDoubleBooking_Update;

DELIMITER //

CREATE TRIGGER trg_NoDoubleBooking_Insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
          AND appointment_date = NEW.appointment_date
          AND status <> 'Cancelled'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END;
//

DELIMITER ;


DELIMITER //

CREATE TRIGGER trg_NoDoubleBooking_Update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
          AND appointment_date = NEW.appointment_date
          AND status <> 'Cancelled'
          AND appointment_id <> OLD.appointment_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END;
//

DELIMITER ;


-- Thành công: khung giờ trống
INSERT INTO Appointments (appointment_id, doctor_id, appointment_date, status)
VALUES (201, 1, '2026-06-01 09:00:00', 'Pending');

-- Bị chặn: trùng với lịch Pending
INSERT INTO Appointments (appointment_id, doctor_id, appointment_date, status)
VALUES (202, 1, '2026-06-01 09:00:00', 'Pending');

-- Thành công: trùng giờ nhưng lịch cũ đã Cancelled
INSERT INTO Appointments (appointment_id, doctor_id, appointment_date, status)
VALUES (203, 2, '2026-06-01 10:00:00', 'Cancelled');

INSERT INTO Appointments (appointment_id, doctor_id, appointment_date, status)
VALUES (204, 2, '2026-06-01 10:00:00', 'Pending');

-- Thành công: update chính nó (không bị tính trùng)
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 201;