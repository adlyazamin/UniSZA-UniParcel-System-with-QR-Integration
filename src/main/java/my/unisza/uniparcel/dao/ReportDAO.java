package my.unisza.uniparcel.dao;

import my.unisza.uniparcel.config.Database;

import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

public class ReportDAO {

    public List<Map<String, Object>> parcelReport(LocalDate from, LocalDate to) throws SQLException {
        return Database.query(
            "SELECT DATE_FORMAT(COALESCE(t.CollectedAt, t.CreatedAt), '%d %b %Y') AS DateText, " +
            "t.QRCodeValue AS TransactionCode, s.Name AS Student, " +
            "GROUP_CONCAT(p.TrackingNo ORDER BY p.TrackingNo SEPARATOR ', ') AS Parcels, " +
            "COALESCE(st.Name, '-') AS CollectedBy, t.Status " +
            "FROM COLLECTION_TRANSACTION t JOIN STUDENT s ON s.StudentID = t.StudentID " +
            "LEFT JOIN STAFF st ON st.StaffID = t.VerifiedByStaffID " +
            "LEFT JOIN COLLECTION_ITEM ci ON ci.TransactionID = t.TransactionID " +
            "LEFT JOIN PARCEL p ON p.ParcelID = ci.ParcelID " +
            "WHERE DATE(COALESCE(t.CollectedAt, t.CreatedAt)) BETWEEN ? AND ? " +
            "GROUP BY t.TransactionID, t.QRCodeValue, s.Name, st.Name, t.CollectedAt, t.CreatedAt, t.Status " +
            "ORDER BY COALESCE(t.CollectedAt, t.CreatedAt) DESC", from, to);
    }

    public List<Map<String, Object>> attendanceReport(LocalDate from, LocalDate to) throws SQLException {
        return Database.query(
            "SELECT DATE_FORMAT(a.WorkDate, '%d %b %Y') AS DateText, st.Name AS StaffName, " +
            "COALESCE(DATE_FORMAT(a.ClockIn, '%h:%i %p'), '-') AS ClockInText, " +
            "COALESCE(DATE_FORMAT(a.ClockOut, '%h:%i %p'), '-') AS ClockOutText, " +
            "a.Status, a.OvertimeHours, m.Name AS RecordedBy " +
            "FROM ATTENDANCE_RECORD a JOIN STAFF st ON st.StaffID = a.StaffID " +
            "JOIN MANAGEMENT m ON m.ManagementID = a.RecordedByManagementID " +
            "WHERE a.WorkDate BETWEEN ? AND ? ORDER BY a.WorkDate DESC, st.Name", from, to);
    }

    public List<Map<String, Object>> payrollReport(LocalDate from, LocalDate to) throws SQLException {
        return Database.query(
            "SELECT DATE_FORMAT(STR_TO_DATE(CONCAT(pr.PayrollYear, '-', LPAD(pr.PayrollMonth, 2, '0'), '-01'), '%Y-%m-%d'), '%M %Y') AS MonthText, " +
            "st.Name AS StaffName, pr.BasicPay, pr.OvertimePay, pr.Allowances, pr.Deductions, pr.NetPay, pr.Status " +
            "FROM PAYROLL_RECORD pr JOIN STAFF st ON st.StaffID = pr.StaffID " +
            "WHERE STR_TO_DATE(CONCAT(pr.PayrollYear, '-', LPAD(pr.PayrollMonth, 2, '0'), '-01'), '%Y-%m-%d') " +
            "BETWEEN DATE_FORMAT(? ,'%Y-%m-01') AND DATE_FORMAT(? ,'%Y-%m-01') " +
            "ORDER BY pr.PayrollYear DESC, pr.PayrollMonth DESC, st.Name", from, to);
    }
}
