DROP DATABASE ClinicDB;
CREATE DATABASE ClinicDB;
USE ClinicDB;

CREATE TABLE Doctors (
    doctor_id INT PRIMARY KEY AUTO_INCREMENT,
    doctor_name VARCHAR(100) NOT NULL,
    specialty VARCHAR(100)
);

CREATE TABLE Patients (
    patient_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20)
);

CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY AUTO_INCREMENT,
    doctor_id INT NOT NULL,
    patient_id INT NOT NULL,
    appointment_time DATETIME NOT NULL,
    status ENUM('Pending', 'Completed', 'Cancelled') DEFAULT 'Pending',

    FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id),
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);


INSERT INTO Doctors (doctor_name, specialty)
VALUES
('Nguyen Van A', 'Cardiology'),
('Tran Thi B', 'Dermatology'),
('Le Van C', 'Neurology'),
('Pham Thi D', 'Pediatrics'),
('Hoang Van E', 'Orthopedics');

INSERT INTO Patients (patient_name, phone)
VALUES
('Nguyen Minh', '0901111111'),
('Tran Hoa', '0902222222'),
('Le Giang', '0903333333'),
('Pham Long', '0904444444'),
('Hoang Mai', '0905555555');

INSERT INTO Appointments (doctor_id, patient_id, appointment_time, status)
VALUES
(1, 1, '2026-05-15 08:00:00', 'Pending'),
(1, 2, '2026-05-15 09:00:00', 'Cancelled'),
(2, 3, '2026-05-15 08:00:00', 'Completed'),
(3, 4, '2026-05-15 10:00:00', 'Pending'),
(4, 5, '2026-05-15 11:00:00', 'Pending');



DELIMITER //

CREATE TRIGGER trg_check_double_booking_insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
	IF EXISTS (
		SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
        AND appointment_time = NEW.appointment_time
        AND status <> 'Cancelled'
    ) THEN
    
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    
    END IF;

END //

DELIMITER ;


DELIMITER //

CREATE TRIGGER trg_check_double_booking_update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
	IF EXISTS (
		SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
        AND appointment_time = NEW.appointment_time
        AND status <> 'Cancelled'
        AND NEW.appointment_id <> appointment_id
    ) THEN
    
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    
    END IF;

END //

DELIMITER ;

-- TEST 1
-- Khung giờ hoàn toàn trống
-- ==> THÀNH CÔNG
INSERT INTO Appointments
(doctor_id, patient_id, appointment_time, status)
VALUES
(1, 3, '2026-05-15 13:00:00', 'Pending');



-- TEST 2
-- Trùng với ca Pending
-- ==> BỊ CHẶN
INSERT INTO Appointments
(doctor_id, patient_id, appointment_time, status)
VALUES
(1, 4, '2026-05-15 08:00:00', 'Pending');


-- TEST 3
-- Trùng với ca Cancelled
-- ==> THÀNH CÔNG
-- Vì lịch 09:00 của doctor_id = 1 đang Cancelled
INSERT INTO Appointments
(doctor_id, patient_id, appointment_time, status)
VALUES
(1, 5, '2026-05-15 09:00:00', 'Pending');



-- TEST 4
-- Update chính nó
-- Pending -> Completed
-- ==> THÀNH CÔNG
-- Không bị nhận diện trùng với chính nó

UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 1;

SELECT * FROM Doctors;
SELECT * FROM Patients;
SELECT * FROM Appointments;