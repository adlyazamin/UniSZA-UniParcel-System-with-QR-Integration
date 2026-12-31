package my.unisza.uniparcel.dao;

import my.unisza.uniparcel.config.Database;

import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

public class CollectionDAO {

    public int expireActive(Connection c, int studentId) throws SQLException {
        return Database.update(c, "UPDATE COLLECTION_TRANSACTION SET Status = 'EXPIRED' WHERE StudentID = ? AND Status = 'ACTIVE'", studentId);
    }

    public int expireActive(int studentId) throws SQLException {
        return Database.update("UPDATE COLLECTION_TRANSACTION SET Status = 'EXPIRED' WHERE StudentID = ? AND Status = 'ACTIVE'", studentId);
    }

    public int create(Connection c, int studentId, String qrCode) throws SQLException {
        return Database.insert(c,
            "INSERT INTO COLLECTION_TRANSACTION (StudentID, QRCodeValue, CreatedAt, Status) VALUES (?, ?, NOW(), 'ACTIVE')",
            studentId, qrCode);
    }

    public void addItem(Connection c, int transactionId, int parcelId) throws SQLException {
        Database.insert(c,
            "INSERT INTO COLLECTION_ITEM (TransactionID, ParcelID, SelectedAt) VALUES (?, ?, NOW())",
            transactionId, parcelId);
    }

    public boolean qrExists(String qrCode) throws SQLException {
        return Database.queryOne("SELECT 1 AS X FROM COLLECTION_TRANSACTION WHERE QRCodeValue = ?", qrCode) != null;
    }

    public Map<String, Object> findActiveByStudent(int studentId) throws SQLException {
        return Database.queryOne(
            "SELECT t.TransactionID, t.StudentID, t.QRCodeValue, t.CreatedAt, t.Status, " +
            "DATE_FORMAT(t.CreatedAt, '%d %b %Y, %h:%i %p') AS CreatedAtText, s.Name AS StudentName " +
            "FROM COLLECTION_TRANSACTION t JOIN STUDENT s ON s.StudentID = t.StudentID " +
            "WHERE t.StudentID = ? AND t.Status = 'ACTIVE' ORDER BY t.TransactionID DESC LIMIT 1", studentId);
    }

    public List<Map<String, Object>> listItems(int transactionId) throws SQLException {
        return Database.query(
            "SELECT ci.ParcelID, p.TrackingNo, p.Courier, " +
            "COALESCE(CONCAT(l.Zone, ', ', l.Shelf), 'Not assigned') AS LocationText, p.ParcelStatus " +
            "FROM COLLECTION_ITEM ci JOIN PARCEL p ON p.ParcelID = ci.ParcelID " +
            "LEFT JOIN STORAGE_LOCATION l ON l.LocationID = p.LocationID " +
            "WHERE ci.TransactionID = ? ORDER BY ci.CollectionItemID", transactionId);
    }

    public Map<String, Object> findByQrCode(String qrCode) throws SQLException {
        return Database.queryOne(
            "SELECT t.TransactionID, t.StudentID, t.QRCodeValue, t.Status, t.CreatedAt, t.CollectedAt, " +
            "DATE_FORMAT(t.CreatedAt, '%d %b %Y, %h:%i %p') AS CreatedAtText, " +
            "DATE_FORMAT(t.CollectedAt, '%d %b %Y, %h:%i %p') AS CollectedAtText, " +
            "s.Name AS StudentName, s.Email AS StudentEmail, s.Programme AS StudentProgramme, s.BlockRoom AS StudentRoom, " +
            "s.StudentID AS StudentNumber, st.Name AS VerifiedByName " +
            "FROM COLLECTION_TRANSACTION t JOIN STUDENT s ON s.StudentID = t.StudentID " +
            "LEFT JOIN STAFF st ON st.StaffID = t.VerifiedByStaffID " +
            "WHERE t.QRCodeValue = ? ORDER BY t.TransactionID DESC LIMIT 1", qrCode);
    }

    public Map<String, Object> lockTransaction(Connection c, int transactionId) throws SQLException {
        return Database.queryOne(c, "SELECT * FROM COLLECTION_TRANSACTION WHERE TransactionID = ? FOR UPDATE", transactionId);
    }

    public List<Map<String, Object>> lockItems(Connection c, int transactionId) throws SQLException {
        return Database.query(c,
            "SELECT p.ParcelID, p.TrackingNo, p.ParcelStatus, s.Name AS StudentName " +
            "FROM COLLECTION_ITEM ci JOIN PARCEL p ON p.ParcelID = ci.ParcelID " +
            "JOIN STUDENT s ON s.StudentID = p.StudentID " +
            "WHERE ci.TransactionID = ? FOR UPDATE", transactionId);
    }

    public int complete(Connection c, int transactionId, int staffId, LocalDateTime when) throws SQLException {
        return Database.update(c,
            "UPDATE COLLECTION_TRANSACTION SET Status = 'COMPLETED', VerifiedByStaffID = ?, CollectedAt = ? WHERE TransactionID = ?",
            staffId, when, transactionId);
    }

    public List<Map<String, Object>> recentCompleted(int limit) throws SQLException {
        return Database.query(
            "SELECT t.TransactionID, t.QRCodeValue, s.Name AS StudentName, t.CollectedAt, " +
            "DATE_FORMAT(t.CollectedAt, '%d %b %Y, %h:%i %p') AS CollectedAtText, " +
            "COUNT(ci.CollectionItemID) AS ParcelCount, st.Name AS VerifiedByName " +
            "FROM COLLECTION_TRANSACTION t JOIN STUDENT s ON s.StudentID = t.StudentID " +
            "LEFT JOIN STAFF st ON st.StaffID = t.VerifiedByStaffID " +
            "LEFT JOIN COLLECTION_ITEM ci ON ci.TransactionID = t.TransactionID " +
            "WHERE t.Status = 'COMPLETED' GROUP BY t.TransactionID ORDER BY t.CollectedAt DESC LIMIT ?", limit);
    }

    public Map<String, Object> statsForStudent(int studentId) throws SQLException {
        return Database.queryOne(
            "SELECT COUNT(*) AS Ready FROM PARCEL WHERE StudentID = ? AND ParcelStatus = 'READY'", studentId);
    }
}
