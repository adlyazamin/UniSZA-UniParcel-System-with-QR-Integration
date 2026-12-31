-- UniParcel demo seed data.
-- Demo accounts:
--   student1 / student123   (Student: Aina Nabila)
--   student2 / student123   (Student: Muhammad Irfan)
--   student3 / student123   (Student: Tan Wei Ling)
--   student4 / student123   (Student: Nurul Izzati)
--   staff1   / staff123     (Staff: Ahmad Firdaus)
--   staff2   / staff123     (Staff: Nurul Huda)
--   staff3   / staff123     (Staff: Mohd Hafiz)
--   staff4   / staff123     (Staff: Siti Mariam)
--   staff5   / staff123     (Staff: Farid Iskandar)
--   staff6   / staff123     (Staff: Aisyah Rahman)
--   manager1 / manager123   (Management: Adly Azamin)
USE UniParcelDB;

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE ANNOUNCEMENT;
TRUNCATE TABLE PAYROLL_RECORD;
TRUNCATE TABLE SALARY_PROFILE;
TRUNCATE TABLE ATTENDANCE_RECORD;
TRUNCATE TABLE COLLECTION_ITEM;
TRUNCATE TABLE COLLECTION_TRANSACTION;
TRUNCATE TABLE PARCEL;
TRUNCATE TABLE STORAGE_LOCATION;
TRUNCATE TABLE MANAGEMENT;
TRUNCATE TABLE STAFF;
TRUNCATE TABLE STUDENT;
TRUNCATE TABLE USER;
SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO USER (UserID, Username, PasswordHash, Role, AccountStatus, CreatedAt) VALUES
(1, 'student1', '$2a$10$/7szDU1avbayFKWqLT0lAuUWLjwDCzkQPgzYxjIG0Mnkr/2SfzjYe', 'STUDENT', 'ACTIVE', '2026-12-01 09:00:00'),
(2, 'student2', '$2a$10$/7szDU1avbayFKWqLT0lAuUWLjwDCzkQPgzYxjIG0Mnkr/2SfzjYe', 'STUDENT', 'ACTIVE', '2026-12-01 09:05:00'),
(3, 'student3', '$2a$10$/7szDU1avbayFKWqLT0lAuUWLjwDCzkQPgzYxjIG0Mnkr/2SfzjYe', 'STUDENT', 'ACTIVE', '2026-12-01 09:10:00'),
(4, 'student4', '$2a$10$/7szDU1avbayFKWqLT0lAuUWLjwDCzkQPgzYxjIG0Mnkr/2SfzjYe', 'STUDENT', 'ACTIVE', '2026-12-01 09:15:00'),
(5, 'staff1', '$2a$10$5K9f1pcQfoJvDoXcC/F.ae9UjB.SOK/odCj.VpqU9y0mF5n4NTRUa', 'STAFF', 'ACTIVE', '2026-12-01 08:30:00'),
(6, 'staff2', '$2a$10$5K9f1pcQfoJvDoXcC/F.ae9UjB.SOK/odCj.VpqU9y0mF5n4NTRUa', 'STAFF', 'ACTIVE', '2026-12-01 08:31:00'),
(7, 'staff3', '$2a$10$5K9f1pcQfoJvDoXcC/F.ae9UjB.SOK/odCj.VpqU9y0mF5n4NTRUa', 'STAFF', 'ACTIVE', '2026-12-01 08:32:00'),
(8, 'staff4', '$2a$10$5K9f1pcQfoJvDoXcC/F.ae9UjB.SOK/odCj.VpqU9y0mF5n4NTRUa', 'STAFF', 'ACTIVE', '2026-12-01 08:33:00'),
(9, 'staff5', '$2a$10$5K9f1pcQfoJvDoXcC/F.ae9UjB.SOK/odCj.VpqU9y0mF5n4NTRUa', 'STAFF', 'ACTIVE', '2026-12-01 08:34:00'),
(10, 'staff6', '$2a$10$5K9f1pcQfoJvDoXcC/F.ae9UjB.SOK/odCj.VpqU9y0mF5n4NTRUa', 'STAFF', 'ACTIVE', '2026-12-01 08:35:00'),
(11, 'manager1', '$2a$10$NebFGD3WIXQHVrqODJyWsufpS5KskE/yvZNcF4DHrHM3sQRCItPSa', 'MANAGEMENT', 'ACTIVE', '2026-12-01 08:00:00');

INSERT INTO STUDENT (StudentID, UserID, Name, Email, Phone, Programme, BlockRoom) VALUES
(1, 1, 'Aina Nabila', 'aina.nabila@unisza.edu.my', '012-345 6789', 'Bachelor of Computer Science', 'Block C, Room 204'),
(2, 2, 'Muhammad Irfan', 'm.irfan@unisza.edu.my', '013-221 4480', 'Bachelor of Information Technology', 'Block A, Room 112'),
(3, 3, 'Tan Wei Ling', 'weiling.tan@unisza.edu.my', '016-778 1290', 'Bachelor of Software Engineering', 'Block B, Room 308'),
(4, 4, 'Nurul Izzati', 'nurul.izzati@unisza.edu.my', '011-2403 7812', 'Bachelor of Computer Science', 'Block D, Room 107');

INSERT INTO STAFF (StaffID, UserID, Name, Email, Phone, Position) VALUES
(1, 5, 'Ahmad Firdaus', 'ahmad.firdaus@unisza.edu.my', '012-555 0101', 'Counter Staff'),
(2, 6, 'Nurul Huda', 'nurul.huda@unisza.edu.my', '012-555 0102', 'Counter Staff'),
(3, 7, 'Mohd Hafiz', 'mohd.hafiz@unisza.edu.my', '012-555 0103', 'Senior Counter Staff'),
(4, 8, 'Siti Mariam', 'siti.mariam@unisza.edu.my', '012-555 0104', 'Counter Staff'),
(5, 9, 'Farid Iskandar', 'farid.iskandar@unisza.edu.my', '012-555 0105', 'Parcel Handler'),
(6, 10, 'Aisyah Rahman', 'aisyah.rahman@unisza.edu.my', '012-555 0106', 'Counter Staff');

INSERT INTO MANAGEMENT (ManagementID, UserID, Name, Email, Phone, Position) VALUES
(1, 11, 'Adly Azamin', 'adly.azamin@unisza.edu.my', '019-876 5432', 'UniParcel Manager');

INSERT INTO STORAGE_LOCATION (LocationID, LocationCode, Zone, Shelf, Capacity, Notes) VALUES
(1, 'LOC-A1', 'Zone A', 'Shelf 1', 20, 'Front counter rack'),
(2, 'LOC-A2', 'Zone A', 'Shelf 2', 20, 'Front counter rack'),
(3, 'LOC-A3', 'Zone A', 'Shelf 3', 20, 'Oversize parcels'),
(4, 'LOC-B1', 'Zone B', 'Shelf 1', 25, 'Standard parcels'),
(5, 'LOC-B2', 'Zone B', 'Shelf 2', 25, 'Standard parcels'),
(6, 'LOC-C1', 'Zone C', 'Shelf 1', 30, 'Back store'),
(7, 'LOC-C2', 'Zone C', 'Shelf 2', 30, 'Back store'),
(8, 'LOC-D1', 'Zone D', 'Shelf 1', 20, 'Temporary holding area');

INSERT INTO PARCEL (ParcelID, TrackingNo, StudentID, RegisteredByStaffID, LocationID, Courier, ArrivalDate, ParcelStatus, CollectedAt) VALUES
(1, 'UP-2401-0891', 1, 1, 1, 'J&T Express', '2026-12-26', 'READY', NULL),
(2, 'UP-2401-0774', 1, 2, 4, 'PosLaju', '2026-12-26', 'READY', NULL),
(3, 'UP-2312-0452', 1, 1, 1, 'Ninja Van', '2026-12-18', 'COLLECTED', '2026-12-18 10:42:00'),
(4, 'UP-2401-0920', 2, 1, 6, 'DHL eCommerce', '2026-12-27', 'READY', NULL),
(5, 'UP-2401-0733', 4, 3, 3, 'J&T Express', '2026-12-22', 'COLLECTED', '2026-12-22 11:20:00'),
(6, 'UP-2401-0710', 3, 2, 5, 'PosLaju', '2026-12-21', 'COLLECTED', '2026-12-23 15:05:00'),
(7, 'UP-2401-0698', 4, 1, 6, 'Ninja Van', '2026-12-20', 'COLLECTED', '2026-12-24 09:50:00'),
(8, 'UP-2401-1002', 3, 4, NULL, 'J&T Express', '2026-12-29', 'ARRIVED', NULL),
(9, 'UP-2401-1011', 2, 4, 6, 'PosLaju', '2026-12-29', 'ARRIVED', NULL),
(10, 'UP-2401-1020', 4, 2, NULL, 'DHL eCommerce', '2026-12-29', 'ARRIVED', NULL);

-- Active collection QR for Aina (student1). Manual code entry demo: COL-20261227-0042
INSERT INTO COLLECTION_TRANSACTION (TransactionID, StudentID, VerifiedByStaffID, QRCodeValue, CreatedAt, Status, CollectedAt) VALUES
(1, 1, NULL, 'COL-20261227-0042', '2026-12-27 10:15:00', 'ACTIVE', NULL),
(2, 1, 1, 'COL-20261218-0008', '2026-12-18 10:30:00', 'COMPLETED', '2026-12-18 10:42:00'),
(3, 4, 3, 'COL-20261222-0012', '2026-12-22 11:05:00', 'COMPLETED', '2026-12-22 11:20:00'),
(4, 3, 2, 'COL-20261223-0015', '2026-12-23 14:50:00', 'COMPLETED', '2026-12-23 15:05:00'),
(5, 4, 1, 'COL-20261224-0018', '2026-12-24 09:35:00', 'COMPLETED', '2026-12-24 09:50:00');

INSERT INTO COLLECTION_ITEM (CollectionItemID, TransactionID, ParcelID, SelectedAt) VALUES
(1, 1, 1, '2026-12-27 10:15:00'),
(2, 1, 2, '2026-12-27 10:15:00'),
(3, 2, 3, '2026-12-18 10:30:00'),
(4, 3, 5, '2026-12-22 11:05:00'),
(5, 4, 6, '2026-12-23 14:50:00'),
(6, 5, 7, '2026-12-24 09:35:00');

INSERT INTO ATTENDANCE_RECORD (AttendanceID, StaffID, RecordedByManagementID, WorkDate, ClockIn, ClockOut, Status, OvertimeHours, Notes) VALUES
(1, 1, 1, '2026-12-27', '08:00:00', '17:02:00', 'PRESENT', 1.03, NULL),
(2, 2, 1, '2026-12-27', '08:04:00', '17:00:00', 'PRESENT', 0.93, NULL),
(3, 3, 1, '2026-12-27', '08:22:00', '17:00:00', 'LATE', 0.63, 'Arrived 22 minutes late'),
(4, 4, 1, '2026-12-27', '08:01:00', '18:30:00', 'PRESENT', 2.48, 'Stock count duty'),
(5, 5, 1, '2026-12-27', '08:00:00', '17:00:00', 'PRESENT', 1.00, NULL),
(6, 6, 1, '2026-12-27', NULL, NULL, 'ABSENT', 0.00, 'Approved annual leave'),
(7, 1, 1, '2026-12-29', '08:00:00', '17:00:00', 'PRESENT', 1.00, NULL),
(8, 2, 1, '2026-12-29', '08:04:00', '17:00:00', 'PRESENT', 0.93, NULL),
(9, 3, 1, '2026-12-29', '08:22:00', '17:00:00', 'LATE', 0.63, NULL),
(10, 4, 1, '2026-12-29', '08:01:00', '18:30:00', 'PRESENT', 2.48, NULL),
(11, 5, 1, '2026-12-29', '08:00:00', '17:00:00', 'PRESENT', 1.00, NULL),
(12, 6, 1, '2026-12-29', '08:00:00', '17:00:00', 'PRESENT', 1.00, 'Returned from leave');

INSERT INTO SALARY_PROFILE (SalaryID, StaffID, BaseSalary, OvertimeRate, Allowance, EffectiveDate) VALUES
(1, 1, 4500.00, 15.00, 300.00, '2026-01-01'),
(2, 2, 4200.00, 12.00, 250.00, '2026-01-01'),
(3, 3, 3800.00, 10.00, 200.00, '2026-01-01'),
(4, 4, 4600.00, 18.00, 300.00, '2026-01-01'),
(5, 5, 4000.00, 14.00, 250.00, '2026-01-01'),
(6, 6, 3600.00, 10.00, 200.00, '2026-01-01');

-- November 2026 payroll is already finalised (for history and report demo).
INSERT INTO PAYROLL_RECORD (PayrollID, StaffID, GeneratedByManagementID, PayrollMonth, PayrollYear, BasicPay, OvertimePay, Allowances, Deductions, NetPay, Status, GeneratedAt) VALUES
(1, 1, 1, 11, 2026, 4500.00, 120.00, 300.00, 225.00, 4695.00, 'FINALISED', '2026-11-28 15:00:00'),
(2, 2, 1, 11, 2026, 4200.00, 90.00, 250.00, 210.00, 4330.00, 'FINALISED', '2026-11-28 15:00:00'),
(3, 3, 1, 11, 2026, 3800.00, 80.00, 200.00, 190.00, 3890.00, 'FINALISED', '2026-11-28 15:00:00'),
(4, 4, 1, 11, 2026, 4600.00, 250.00, 300.00, 230.00, 4920.00, 'FINALISED', '2026-11-28 15:00:00'),
(5, 5, 1, 11, 2026, 4000.00, 100.00, 250.00, 200.00, 4150.00, 'FINALISED', '2026-11-28 15:00:00'),
(6, 6, 1, 11, 2026, 3600.00, 0.00, 200.00, 180.00, 3620.00, 'FINALISED', '2026-11-28 15:00:00');

INSERT INTO ANNOUNCEMENT (AnnouncementID, ManagementID, Title, Content, Audience, PostedAt, Status) VALUES
(1, 1, 'UniParcel closes at 4:30 PM on Friday', 'The counter will close early for a staff briefing. Please collect your parcels before 4:00 PM.', 'ALL', '2026-12-26 09:00:00', 'PUBLISHED'),
(2, 1, 'Collection counter closed on public holiday', 'UniParcel will be closed on 25 December. Normal collection hours resume on 26 December.', 'STUDENTS', '2026-12-22 08:30:00', 'PUBLISHED'),
(3, 1, 'QR scanner SOP refresher for staff', 'Please review the updated steps for scanning QR codes and confirming parcel handover.', 'STAFF', '2026-12-19 14:00:00', 'PUBLISHED'),
(4, 1, 'Semester break collection hours', 'Draft notice: collection hours during the semester break will be announced after the management meeting.', 'ALL', '2026-12-28 11:00:00', 'DRAFT');
