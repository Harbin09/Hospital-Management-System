CREATE DATABASE IF NOT EXISTS hospital_management;
USE hospital_management;
CREATE TABLE Department (DepartmentID INT PRIMARY KEY, DepartmentName VARCHAR(80) NOT NULL UNIQUE, Location VARCHAR(80), ContactNumber VARCHAR(20), Status VARCHAR(20) NOT NULL CHECK(Status IN ('Active','Inactive')));
CREATE TABLE Patient (PatientID BIGINT PRIMARY KEY, Name VARCHAR(80) NOT NULL, DateOfBirth DATE NOT NULL, Gender VARCHAR(20) NOT NULL, Phone VARCHAR(20) NOT NULL, Email VARCHAR(120) UNIQUE, RegistrationDate DATE NOT NULL, Status VARCHAR(20) NOT NULL CHECK(Status IN ('Active','Inactive')));
CREATE TABLE Doctor (DoctorID BIGINT PRIMARY KEY, DepartmentID INT NOT NULL, Name VARCHAR(80) NOT NULL, Phone VARCHAR(20) NOT NULL, Email VARCHAR(120) UNIQUE, Specialization VARCHAR(80) NOT NULL, LicenseNumber VARCHAR(40) NOT NULL UNIQUE, Status VARCHAR(20) NOT NULL CHECK(Status IN ('Active','Inactive')), FOREIGN KEY(DepartmentID) REFERENCES Department(DepartmentID) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE PatientAddress (AddressID BIGINT PRIMARY KEY, PatientID BIGINT NOT NULL, HouseOrFlat VARCHAR(40) NOT NULL, Street VARCHAR(100) NOT NULL, Locality VARCHAR(100), City VARCHAR(60) NOT NULL, State VARCHAR(60) NOT NULL, PostalCode VARCHAR(10) NOT NULL, AddressLabel VARCHAR(30) NOT NULL, IsDefault BOOLEAN NOT NULL DEFAULT FALSE, FOREIGN KEY(PatientID) REFERENCES Patient(PatientID) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE Appointment (AppointmentID BIGINT PRIMARY KEY, PatientID BIGINT NOT NULL, DoctorID BIGINT NOT NULL, AppointmentDateTime TIMESTAMP NOT NULL, Reason VARCHAR(255), Status VARCHAR(20) NOT NULL CHECK(Status IN ('Scheduled','Confirmed','Completed','Cancelled','NoShow')), Notes TEXT, FOREIGN KEY(PatientID) REFERENCES Patient(PatientID) ON UPDATE CASCADE ON DELETE RESTRICT, FOREIGN KEY(DoctorID) REFERENCES Doctor(DoctorID) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE Admission (AdmissionID BIGINT PRIMARY KEY, PatientID BIGINT NOT NULL, AdmitDateTime TIMESTAMP NOT NULL, DischargeDateTime TIMESTAMP, AdmissionType VARCHAR(20) NOT NULL CHECK(AdmissionType IN ('Emergency','Planned','Observation')), Status VARCHAR(20) NOT NULL CHECK(Status IN ('Admitted','Discharged','Cancelled')), CHECK(DischargeDateTime IS NULL OR DischargeDateTime>=AdmitDateTime), FOREIGN KEY(PatientID) REFERENCES Patient(PatientID) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE Room (RoomID INT PRIMARY KEY, RoomNumber VARCHAR(20) NOT NULL UNIQUE, RoomType VARCHAR(20) NOT NULL CHECK(RoomType IN ('General','SemiPrivate','Private','ICU')), Floor INT NOT NULL CHECK(Floor>=0), DailyRate DECIMAL(10,2) NOT NULL CHECK(DailyRate>=0), Status VARCHAR(20) NOT NULL CHECK(Status IN ('Available','Occupied','Maintenance')));
CREATE TABLE RoomAssignment (AdmissionID BIGINT NOT NULL, RoomID INT NOT NULL, AssignedFrom TIMESTAMP NOT NULL, AssignedTo TIMESTAMP, PRIMARY KEY(AdmissionID,RoomID,AssignedFrom), CHECK(AssignedTo IS NULL OR AssignedTo>=AssignedFrom), FOREIGN KEY(AdmissionID) REFERENCES Admission(AdmissionID) ON UPDATE CASCADE ON DELETE RESTRICT, FOREIGN KEY(RoomID) REFERENCES Room(RoomID) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE Prescription (PrescriptionID BIGINT PRIMARY KEY, PatientID BIGINT NOT NULL, DoctorID BIGINT NOT NULL, PrescriptionDate DATE NOT NULL, Instructions TEXT, Status VARCHAR(20) NOT NULL CHECK(Status IN ('Active','Completed','Cancelled')), FOREIGN KEY(PatientID) REFERENCES Patient(PatientID) ON UPDATE CASCADE ON DELETE RESTRICT, FOREIGN KEY(DoctorID) REFERENCES Doctor(DoctorID) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE PrescriptionItem (PrescriptionID BIGINT NOT NULL, LineNo INT NOT NULL CHECK(LineNo>0), MedicineName VARCHAR(120) NOT NULL, Dosage VARCHAR(80) NOT NULL, Frequency VARCHAR(80) NOT NULL, Duration VARCHAR(50) NOT NULL, Instructions VARCHAR(255), PRIMARY KEY(PrescriptionID,LineNo), FOREIGN KEY(PrescriptionID) REFERENCES Prescription(PrescriptionID) ON UPDATE CASCADE ON DELETE CASCADE);
CREATE TABLE LabTest (LabTestID BIGINT PRIMARY KEY, PatientID BIGINT NOT NULL, DoctorID BIGINT NOT NULL, TestName VARCHAR(120) NOT NULL, RequestedAt TIMESTAMP NOT NULL, CompletedAt TIMESTAMP, Result TEXT, TestStatus VARCHAR(20) NOT NULL CHECK(TestStatus IN ('Requested','InProgress','Completed','Cancelled')), CHECK(TestStatus<>'Completed' OR CompletedAt IS NOT NULL), FOREIGN KEY(PatientID) REFERENCES Patient(PatientID) ON UPDATE CASCADE ON DELETE RESTRICT, FOREIGN KEY(DoctorID) REFERENCES Doctor(DoctorID) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE Invoice (InvoiceID BIGINT PRIMARY KEY, PatientID BIGINT NOT NULL, InvoiceDate DATE NOT NULL, Subtotal DECIMAL(12,2) NOT NULL CHECK(Subtotal>=0), DiscountAmount DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK(DiscountAmount>=0), TaxAmount DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK(TaxAmount>=0), TotalAmount DECIMAL(12,2) NOT NULL CHECK(TotalAmount>=0), InvoiceStatus VARCHAR(20) NOT NULL CHECK(InvoiceStatus IN ('Draft','Issued','PartiallyPaid','Paid','Cancelled')), FOREIGN KEY(PatientID) REFERENCES Patient(PatientID) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE Payment (PaymentID BIGINT PRIMARY KEY, InvoiceID BIGINT NOT NULL, PaymentMethod VARCHAR(20) NOT NULL CHECK(PaymentMethod IN ('Cash','Card','UPI','NetBanking')), Amount DECIMAL(12,2) NOT NULL CHECK(Amount>0), TransactionReference VARCHAR(100) UNIQUE, PaymentStatus VARCHAR(20) NOT NULL CHECK(PaymentStatus IN ('Pending','Successful','Failed','Refunded')), PaidAt TIMESTAMP, FOREIGN KEY(InvoiceID) REFERENCES Invoice(InvoiceID) ON UPDATE CASCADE ON DELETE RESTRICT);

-- Sample rows
INSERT INTO Department VALUES(10,'Cardiology','Block A','0172-5550101','Active');
INSERT INTO Patient VALUES(1001,'Aarav Sharma','2002-04-12','Male','9876500001','aarav@example.com','2025-01-10','Active');
INSERT INTO Doctor VALUES(501,10,'Dr. Kavita Rao','9876500101','k.rao@hospital.test','Cardiology','LIC-501','Active');
INSERT INTO PatientAddress VALUES(9001,1001,'12A','Sector 8','North','Chandigarh','Chandigarh','160009','Home',TRUE);
INSERT INTO Appointment VALUES(7001,1001,501,'2025-03-01 10:30:00','Check-up','Confirmed','Follow-up');
INSERT INTO Admission VALUES(8001,1001,'2025-03-02 08:00:00',NULL,'Emergency','Admitted');
INSERT INTO Room VALUES(301,'A-301','Private',3,4500.00,'Occupied');
INSERT INTO RoomAssignment VALUES(8001,301,'2025-03-02 08:30:00',NULL);
INSERT INTO Prescription VALUES(6001,1001,501,'2025-03-02','Take after meals','Active');
INSERT INTO PrescriptionItem VALUES(6001,1,'Medicine X','500 mg','Twice daily','5 days','After food');
INSERT INTO LabTest VALUES(4001,1001,501,'ECG','2025-03-02 09:00:00','2025-03-02 09:15:00','Normal','Completed');
INSERT INTO Invoice VALUES(3001,1001,'2025-03-03',5000,0,250,5250,'Issued');
INSERT INTO Payment VALUES(2001,3001,'UPI',2500,'TXN-HOSP-2001','Successful','2025-03-03 12:00:00');
USE hospital_management;
show tables;

SELECT * FROM Department;
SELECT * FROM Doctor;
SELECT * FROM Patient;
SELECT * FROM PatientAddress;
SELECT * FROM Room;
SELECT * FROM Appointment;
SELECT * FROM Admission;
SELECT * FROM RoomAssignment;
SELECT * FROM Prescription;
SELECT * FROM PrescriptionItem;
SELECT * FROM LabTest;
SELECT * FROM Invoice;
SELECT * FROM Payment;

DROP FUNCTION IF EXISTS fn_invoice_outstanding_balance;
DROP FUNCTION IF EXISTS fn_patient_total_outstanding;

DELIMITER $$
CREATE FUNCTION fn_invoice_outstanding_balance(p_invoice_id BIGINT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_balance DECIMAL(12,2) DEFAULT NULL;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_balance = NULL;

    IF p_invoice_id IS NULL THEN
        RETURN NULL;
    END IF;

    SELECT i.TotalAmount -
           COALESCE((
               SELECT SUM(py.Amount)
               FROM Payment py
               WHERE py.InvoiceID = i.InvoiceID
                 AND py.PaymentStatus = 'Successful'
           ), 0.00)
      INTO v_balance
      FROM Invoice i
     WHERE i.InvoiceID = p_invoice_id;

    RETURN v_balance;
END$$


CREATE FUNCTION fn_patient_total_outstanding(p_patient_id BIGINT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(12,2) DEFAULT 0.00;

    IF p_patient_id IS NULL THEN
        RETURN 0.00;
    END IF;

    SELECT COALESCE(
               SUM(i.TotalAmount - COALESCE(p.PaidAmount, 0.00)),
               0.00
           )
      INTO v_total
      FROM Invoice i
      LEFT JOIN (
          SELECT InvoiceID, SUM(Amount) AS PaidAmount
          FROM Payment
          WHERE PaymentStatus = 'Successful'
          GROUP BY InvoiceID
      ) p ON p.InvoiceID = i.InvoiceID
     WHERE i.PatientID = p_patient_id;

    RETURN v_total;
END$$

DELIMITER ;
DROP TRIGGER IF EXISTS trg_invoice_calculate_total;
DROP TRIGGER IF EXISTS trg_payment_prevent_overpayment;

DELIMITER $$

CREATE TRIGGER trg_invoice_calculate_total
BEFORE INSERT ON Invoice
FOR EACH ROW
BEGIN
    IF NEW.Subtotal IS NULL OR NEW.Subtotal < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invoice subtotal must be zero or greater';
    END IF;

    IF NEW.DiscountAmount IS NULL OR NEW.DiscountAmount < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invoice discount cannot be negative';
    END IF;

    IF NEW.TaxAmount IS NULL OR NEW.TaxAmount < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invoice tax cannot be negative';
    END IF;

    IF NEW.DiscountAmount > NEW.Subtotal THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invoice discount cannot exceed subtotal';
    END IF;

    SET NEW.TotalAmount =
        ROUND(NEW.Subtotal - NEW.DiscountAmount + NEW.TaxAmount, 2);
END$$

CREATE TRIGGER trg_payment_prevent_overpayment
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN
    DECLARE v_invoice_total DECIMAL(12,2) DEFAULT NULL;
    DECLARE v_paid_so_far DECIMAL(12,2) DEFAULT 0.00;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_invoice_total = NULL;

    IF NEW.Amount IS NULL OR NEW.Amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment amount must be greater than zero';
    END IF;

    IF NEW.PaymentStatus = 'Successful' THEN

        SELECT TotalAmount
          INTO v_invoice_total
          FROM Invoice
         WHERE InvoiceID = NEW.InvoiceID;

        IF v_invoice_total IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Referenced invoice does not exist';
        END IF;

        SELECT COALESCE(SUM(Amount), 0.00)
          INTO v_paid_so_far
          FROM Payment
         WHERE InvoiceID = NEW.InvoiceID
           AND PaymentStatus = 'Successful';

        IF v_paid_so_far + NEW.Amount > v_invoice_total THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Payment exceeds the outstanding invoice balance';
        END IF;
    END IF;
END$$

DELIMITER ;



DROP PROCEDURE IF EXISTS sp_patient_invoice_summary;
DROP PROCEDURE IF EXISTS sp_department_activity_report;

DELIMITER $$

CREATE PROCEDURE sp_patient_invoice_summary(IN p_patient_id BIGINT)
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_invoice_id BIGINT;
    DECLARE v_invoice_date DATE;
    DECLARE v_invoice_total DECIMAL(12,2);
    DECLARE v_invoice_status VARCHAR(30);
    DECLARE v_outstanding DECIMAL(12,2);

    DECLARE cur_patient_invoices CURSOR FOR
        SELECT InvoiceID, InvoiceDate, TotalAmount, InvoiceStatus
        FROM Invoice
        WHERE PatientID = p_patient_id
        ORDER BY InvoiceDate, InvoiceID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_patient_invoice_summary;
        RESIGNAL;
    END;

    IF p_patient_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'PatientID cannot be NULL';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM Patient WHERE PatientID = p_patient_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Patient does not exist';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_patient_invoice_summary;

    CREATE TEMPORARY TABLE tmp_patient_invoice_summary (
        InvoiceID BIGINT,
        InvoiceDate DATE,
        InvoiceTotal DECIMAL(12,2),
        InvoiceStatus VARCHAR(30),
        OutstandingBalance DECIMAL(12,2)
    );

    OPEN cur_patient_invoices;

    invoice_loop: LOOP
        FETCH cur_patient_invoices
        INTO v_invoice_id, v_invoice_date,
             v_invoice_total, v_invoice_status;

        IF v_done THEN
            LEAVE invoice_loop;
        END IF;

        SET v_outstanding =
            fn_invoice_outstanding_balance(v_invoice_id);

        INSERT INTO tmp_patient_invoice_summary
        VALUES (
            v_invoice_id,
            v_invoice_date,
            v_invoice_total,
            v_invoice_status,
            v_outstanding
        );
    END LOOP;

    CLOSE cur_patient_invoices;

    SELECT *
    FROM tmp_patient_invoice_summary
    ORDER BY InvoiceDate, InvoiceID;

    DROP TEMPORARY TABLE IF EXISTS tmp_patient_invoice_summary;
END$$


CREATE PROCEDURE sp_department_activity_report(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_department_id INT;
    DECLARE v_department_name VARCHAR(80);
    DECLARE v_department_status VARCHAR(30);
    DECLARE v_doctor_count INT DEFAULT 0;
    DECLARE v_appointment_count INT DEFAULT 0;

    DECLARE cur_department_list CURSOR FOR
        SELECT DepartmentID, DepartmentName, Status
        FROM Department
        ORDER BY DepartmentName;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_department_activity;
        RESIGNAL;
    END;

    IF p_start_date IS NULL OR p_end_date IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Start date and end date are required';
    END IF;

    IF p_start_date > p_end_date THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Start date cannot be later than end date';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_department_activity;

    CREATE TEMPORARY TABLE tmp_department_activity (
        DepartmentID INT,
        DepartmentName VARCHAR(80),
        DepartmentStatus VARCHAR(30),
        DoctorCount INT,
        AppointmentCount INT
    );

    OPEN cur_department_list;

    department_loop: LOOP
        FETCH cur_department_list
        INTO v_department_id, v_department_name, v_department_status;

        IF v_done THEN
            LEAVE department_loop;
        END IF;

        SELECT COUNT(*)
          INTO v_doctor_count
          FROM Doctor
         WHERE DepartmentID = v_department_id;

        SELECT COUNT(*)
          INTO v_appointment_count
          FROM Appointment a
          JOIN Doctor d ON d.DoctorID = a.DoctorID
         WHERE d.DepartmentID = v_department_id
           AND a.AppointmentDateTime >= p_start_date
           AND a.AppointmentDateTime < DATE_ADD(p_end_date, INTERVAL 1 DAY);

        INSERT INTO tmp_department_activity
        VALUES (
            v_department_id,
            v_department_name,
            v_department_status,
            v_doctor_count,
            v_appointment_count
        );
    END LOOP;

    CLOSE cur_department_list;

    SELECT *
    FROM tmp_department_activity
    ORDER BY DepartmentName;

    DROP TEMPORARY TABLE IF EXISTS tmp_department_activity;
END$$

DELIMITER ;


SELECT fn_invoice_outstanding_balance(3001) AS InvoiceOutstandingBalance;

SELECT fn_patient_total_outstanding(
    (SELECT PatientID FROM Patient WHERE Name = 'Aarav Sharma' LIMIT 1)
) AS PatientTotalOutstanding;

SET @patient_id = (
    SELECT PatientID
    FROM Patient
    WHERE Name = 'Aarav Sharma'
    LIMIT 1
);

CALL sp_patient_invoice_summary(@patient_id);

CALL sp_department_activity_report('2025-01-01', '2025-12-31');

SELECT fn_invoice_outstanding_balance(999999) AS UnknownInvoiceBalance;
SELECT fn_patient_total_outstanding(NULL) AS NullPatientOutstanding;

SHOW TRIGGERS FROM hospital_management;

SHOW PROCEDURE STATUS
WHERE Db = 'hospital_management'
  AND Name IN ('sp_patient_invoice_summary', 'sp_department_activity_report');

SHOW FUNCTION STATUS
WHERE Db = 'hospital_management'
  AND Name IN ('fn_invoice_outstanding_balance', 'fn_patient_total_outstanding');
