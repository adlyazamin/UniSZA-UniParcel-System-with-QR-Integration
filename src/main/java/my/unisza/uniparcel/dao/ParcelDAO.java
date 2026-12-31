package my.unisza.uniparcel.dao;

import my.unisza.uniparcel.config.Database;

import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

public class ParcelDAO {

    public List<Map<String, Object>> listByStudent(int studentId) throws SQLException {
        return Database.query(
            "SELECT p.ParcelID, p.TrackingNo, p.Courier, p.ArrivalDate, " +
            "DATE_FORMAT(p.ArrivalDate, '%d %b %Y') AS ArrivalDateText, p.ParcelStatus, " +
            "CASE p.ParcelStatus WHEN 'READY' THEN 'Ready' WHEN 'COLLECTED' THEN 'Collected' ELSE 'Arrived' END AS StatusLabel, " +
            "COALESCE(CONCAT(l.Zone, ', ', l.Shelf), 'Not assigned') AS LocationText, " +
            "DATE_FORMAT(p.CollectedAt, '%d %b %Y, %h:%i %p') AS CollectedAtText, " +
            "st.Name AS RegisteredBy, l.LocationCode " +
            "FROM PARCEL p " +
            "LEFT JOIN STORAGE_LOCATION l ON l.LocationID = p.LocationID " +
            "JOIN STAFF st ON st.StaffID = p.RegisteredByStaffID " +
            "WHERE p.StudentID = ? " +
            "ORDER BY FIELD(p.ParcelStatus, 'READY', 'ARRIVED', 'COLLECTED'), p.ArrivalDate DESC, p.ParcelID DESC", studentId);
    }

    public List<Map<String, Object>> listReadyByStudent(int studentId) throws SQLException {
        return Database.query(
            "SELECT p.ParcelID, p.TrackingNo, p.Courier, p.ArrivalDate, " +
            "DATE_FORMAT(p.ArrivalDate, '%d %b %Y') AS ArrivalDateText, p.ParcelStatus, " +
            "COALESCE(CONCAT(l.Zone, ', ', l.Shelf), 'Not assigned') AS LocationText, l.LocationCode " +
            "FROM PARCEL p LEFT JOIN STORAGE_LOCATION l ON l.LocationID = p.LocationID " +
            "WHERE p.StudentID = ? AND p.ParcelStatus = 'READY' ORDER BY p.ArrivalDate, p.ParcelID", studentId);
    }

    public Map<String, Object> findById(int parcelId) throws SQLException {
        return Database.queryOne(
            "SELECT p.*, s.Name AS StudentName, COALESCE(CONCAT(l.Zone, ', ', l.Shelf), 'Not assigned') AS LocationText " +
            "FROM PARCEL p JOIN STUDENT s ON s.StudentID = p.StudentID " +
            "LEFT JOIN STORAGE_LOCATION l ON l.LocationID = p.LocationID WHERE p.ParcelID = ?", parcelId);
    }

    public Map<String, Object> findById(java.sql.Connection c, int parcelId) throws SQLException {
        return Database.queryOne(c,
            "SELECT p.*, s.Name AS StudentName FROM PARCEL p JOIN STUDENT s ON s.StudentID = p.StudentID WHERE p.ParcelID = ? FOR UPDATE", parcelId);
    }

    public Map<String, Object> findByTracking(String trackingNo) throws SQLException {
        return Database.queryOne(
            "SELECT p.ParcelID, p.TrackingNo, p.Courier, p.ParcelStatus, s.Name AS StudentName, " +
            "DATE_FORMAT(p.ArrivalDate, '%d %b %Y') AS ArrivalDateText, " +
            "COALESCE(CONCAT(l.Zone, ', ', l.Shelf), 'Not assigned') AS LocationText, l.LocationCode, " +
            "DATE_FORMAT(p.CollectedAt, '%d %b %Y, %h:%i %p') AS CollectedAtText " +
            "FROM PARCEL p JOIN STUDENT s ON s.StudentID = p.StudentID " +
            "LEFT JOIN STORAGE_LOCATION l ON l.LocationID = p.LocationID WHERE p.TrackingNo = ?", trackingNo);
    }

    public boolean trackingExists(String trackingNo) throws SQLException {
        return Database.queryOne("SELECT 1 AS X FROM PARCEL WHERE TrackingNo = ?", trackingNo) != null;
    }

    public int register(String trackingNo, int studentId, int staffId, String courier, LocalDate arrivalDate) throws SQLException {
        return Database.insert(
            "INSERT INTO PARCEL (TrackingNo, StudentID, RegisteredByStaffID, LocationID, Courier, ArrivalDate, ParcelStatus) " +
            "VALUES (?, ?, ?, NULL, ?, ?, 'ARRIVED')",
            trackingNo, studentId, staffId, courier, arrivalDate);
    }

    public int updateStatus(int parcelId, String status) throws SQLException {
        return Database.update("UPDATE PARCEL SET ParcelStatus = ? WHERE ParcelID = ?", status, parcelId);
    }

    public int markReady(int parcelId) throws SQLException {
        return Database.update("UPDATE PARCEL SET ParcelStatus = 'READY' WHERE ParcelID = ? AND ParcelStatus = 'ARRIVED' AND LocationID IS NOT NULL", parcelId);
    }

    public int markCollected(java.sql.Connection c, int parcelId, java.time.LocalDateTime when) throws SQLException {
        return Database.update(c, "UPDATE PARCEL SET ParcelStatus = 'COLLECTED', CollectedAt = ? WHERE ParcelID = ?", when, parcelId);
    }

    public List<Map<String, Object>> listRecent(int limit) throws SQLException {
        return Database.query(
            "SELECT p.ParcelID, p.TrackingNo, p.Courier, p.LocationID, s.Name AS StudentName, " +
            "COALESCE(CONCAT(l.Zone, ', ', l.Shelf), 'Not assigned') AS LocationText, p.ParcelStatus, " +
            "CASE p.ParcelStatus WHEN 'READY' THEN 'Ready' WHEN 'COLLECTED' THEN 'Collected' ELSE 'Arrived' END AS StatusLabel, " +
            "DATE_FORMAT(p.ArrivalDate, '%d %b %Y') AS ArrivalDateText " +
            "FROM PARCEL p JOIN STUDENT s ON s.StudentID = p.StudentID " +
            "LEFT JOIN STORAGE_LOCATION l ON l.LocationID = p.LocationID " +
            "ORDER BY p.ArrivalDate DESC, p.ParcelID DESC LIMIT ?", limit);
    }

    public Map<String, Object> counts() throws SQLException {
        return Database.queryOne(
            "SELECT COUNT(*) AS Total, " +
            "COALESCE(SUM(ParcelStatus = 'READY'), 0) AS Ready, " +
            "COALESCE(SUM(ParcelStatus = 'ARRIVED'), 0) AS Arrived, " +
            "COALESCE(SUM(ParcelStatus = 'COLLECTED'), 0) AS Collected, " +
            "COALESCE(SUM(ParcelStatus <> 'COLLECTED' AND LocationID IS NULL), 0) AS Unassigned " +
            "FROM PARCEL");
    }

    public Map<String, Object> parcelsPerDay() throws SQLException {
        return Database.queryOne("SELECT COUNT(*) AS C FROM PARCEL WHERE ArrivalDate = CURDATE()");
    }

    public List<Map<String, Object>> last7DaysCounts() throws SQLException {
        return Database.query(
            "SELECT DATE_FORMAT(ArrivalDate, '%Y-%m-%d') AS D, COUNT(*) AS C FROM PARCEL " +
            "WHERE ArrivalDate BETWEEN DATE_SUB(CURDATE(), INTERVAL 6 DAY) AND CURDATE() GROUP BY ArrivalDate");
    }

    public List<Map<String, Object>> listForAssignment() throws SQLException {
        return Database.query(
            "SELECT p.ParcelID, p.TrackingNo, p.ParcelStatus, s.Name AS StudentName, p.LocationID, " +
            "COALESCE(CONCAT(l.Zone, ', ', l.Shelf), 'Not assigned') AS LocationText, p.ArrivalDate " +
            "FROM PARCEL p JOIN STUDENT s ON s.StudentID = p.StudentID " +
            "LEFT JOIN STORAGE_LOCATION l ON l.LocationID = p.LocationID " +
            "WHERE p.ParcelStatus <> 'COLLECTED' ORDER BY FIELD(p.ParcelStatus, 'ARRIVED', 'READY'), p.ArrivalDate, p.ParcelID");
    }

    public List<Map<String, Object>> listByStatus(String status) throws SQLException {
        return Database.query(
            "SELECT p.ParcelID, p.TrackingNo, s.Name AS StudentName, p.ParcelStatus, " +
            "COALESCE(CONCAT(l.Zone, ', ', l.Shelf), 'Not assigned') AS LocationText, " +
            "DATE_FORMAT(p.ArrivalDate, '%d %b %Y') AS ArrivalDateText " +
            "FROM PARCEL p JOIN STUDENT s ON s.StudentID = p.StudentID " +
            "LEFT JOIN STORAGE_LOCATION l ON l.LocationID = p.LocationID WHERE p.ParcelStatus = ? ORDER BY p.ArrivalDate, p.ParcelID", status);
    }
}
