package my.unisza.uniparcel.dao;

import my.unisza.uniparcel.config.Database;

import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;
import java.util.Map;

public class AttendanceDAO {

    public List<Map<String, Object>> listByMonth(String yyyyMm) throws SQLException {
        return Database.query(
            "SELECT a.AttendanceID, a.StaffID, st.Name AS StaffName, a.WorkDate, " +
            "DATE_FORMAT(a.WorkDate, '%d %b %Y') AS WorkDateText, " +
            "COALESCE(DATE_FORMAT(a.ClockIn, '%h:%i %p'), '-') AS ClockInText, " +
            "COALESCE(DATE_FORMAT(a.ClockOut, '%h:%i %p'), '-') AS ClockOutText, " +
            "a.Status, a.OvertimeHours, a.Notes, m.Name AS RecordedBy, " +
            "DATE_FORMAT(a.WorkDate, '%Y-%m-%d') AS WorkDateRaw, " +
            "COALESCE(DATE_FORMAT(a.ClockIn, '%H:%i'), '') AS ClockInRaw, " +
            "COALESCE(DATE_FORMAT(a.ClockOut, '%H:%i'), '') AS ClockOutRaw " +
            "FROM ATTENDANCE_RECORD a JOIN STAFF st ON st.StaffID = a.StaffID " +
            "JOIN MANAGEMENT m ON m.ManagementID = a.RecordedByManagementID " +
            "WHERE DATE_FORMAT(a.WorkDate, '%Y-%m') = ? " +
            "ORDER BY a.WorkDate DESC, st.Name", yyyyMm);
    }

    public Map<String, Object> findById(int attendanceId) throws SQLException {
        return Database.queryOne(
            "SELECT a.*, st.Name AS StaffName, DATE_FORMAT(a.WorkDate, '%Y-%m-%d') AS WorkDateRaw, " +
            "COALESCE(DATE_FORMAT(a.ClockIn, '%H:%i'), '') AS ClockInRaw, " +
            "COALESCE(DATE_FORMAT(a.ClockOut, '%H:%i'), '') AS ClockOutRaw " +
            "FROM ATTENDANCE_RECORD a JOIN STAFF st ON st.StaffID = a.StaffID WHERE a.AttendanceID = ?", attendanceId);
    }

    public void upsert(int staffId, int managementId, LocalDate workDate, LocalTime clockIn, LocalTime clockOut,
                       String status, double overtimeHours, String notes) throws SQLException {
        Database.update(
            "INSERT INTO ATTENDANCE_RECORD (StaffID, RecordedByManagementID, WorkDate, ClockIn, ClockOut, Status, OvertimeHours, Notes) " +
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?) " +
            "ON DUPLICATE KEY UPDATE RecordedByManagementID = VALUES(RecordedByManagementID), ClockIn = VALUES(ClockIn), " +
            "ClockOut = VALUES(ClockOut), Status = VALUES(Status), OvertimeHours = VALUES(OvertimeHours), Notes = VALUES(Notes)",
            staffId, managementId, workDate, clockIn, clockOut, status, overtimeHours, notes == null ? "" : notes.trim());
    }

    public Map<String, Object> statsForMonth(String yyyyMm) throws SQLException {
        return Database.queryOne(
            "SELECT COUNT(*) AS Records, " +
            "COALESCE(SUM(Status = 'PRESENT'), 0) AS PresentDays, " +
            "COALESCE(SUM(Status = 'LATE'), 0) AS LateDays, " +
            "COALESCE(SUM(Status = 'ABSENT'), 0) AS AbsentDays, " +
            "COALESCE(SUM(Status = 'LEAVE'), 0) AS LeaveDays, " +
            "COALESCE(SUM(OvertimeHours), 0) AS OvertimeHours " +
            "FROM ATTENDANCE_RECORD WHERE DATE_FORMAT(WorkDate, '%Y-%m') = ?", yyyyMm);
    }

    public List<Map<String, Object>> recentForDashboard(int limit) throws SQLException {
        return Database.query(
            "SELECT st.Name AS StaffName, DATE_FORMAT(a.WorkDate, '%d %b %Y') AS WorkDateText, " +
            "COALESCE(DATE_FORMAT(a.ClockIn, '%h:%i %p'), '-') AS ClockInText, a.Status " +
            "FROM ATTENDANCE_RECORD a JOIN STAFF st ON st.StaffID = a.StaffID " +
            "ORDER BY a.WorkDate DESC, a.AttendanceID DESC LIMIT ?", limit);
    }

    public List<Map<String, Object>> overtimeByStaffForMonth(int month, int year) throws SQLException {
        return Database.query(
            "SELECT StaffID, COALESCE(SUM(OvertimeHours), 0) AS OvertimeHours, COUNT(*) AS Records " +
            "FROM ATTENDANCE_RECORD WHERE YEAR(WorkDate) = ? AND MONTH(WorkDate) = ? GROUP BY StaffID", year, month);
    }
}
