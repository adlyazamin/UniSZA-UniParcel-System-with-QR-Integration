package my.unisza.uniparcel.dao;

import my.unisza.uniparcel.config.Database;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

public class PayrollDAO {

    public List<Map<String, Object>> listStaffWithSalary() throws SQLException {
        return Database.query(
            "SELECT st.StaffID, st.Name AS StaffName, st.Position, sp.SalaryID, sp.BaseSalary, sp.OvertimeRate, " +
            "sp.Allowance, sp.EffectiveDate, DATE_FORMAT(sp.EffectiveDate, '%d %b %Y') AS EffectiveDateText, " +
            "CASE WHEN sp.SalaryID IS NULL THEN 0 ELSE 1 END AS HasSalary " +
            "FROM STAFF st JOIN USER u ON u.UserID = st.UserID " +
            "LEFT JOIN SALARY_PROFILE sp ON sp.StaffID = st.StaffID " +
            "ORDER BY st.Name");
    }

    public void upsertSalary(int staffId, java.math.BigDecimal base, java.math.BigDecimal overtimeRate,
                             java.math.BigDecimal allowance, java.time.LocalDate effectiveDate) throws SQLException {
        Database.update(
            "INSERT INTO SALARY_PROFILE (StaffID, BaseSalary, OvertimeRate, Allowance, EffectiveDate) VALUES (?, ?, ?, ?, ?) " +
            "ON DUPLICATE KEY UPDATE BaseSalary = VALUES(BaseSalary), OvertimeRate = VALUES(OvertimeRate), " +
            "Allowance = VALUES(Allowance), EffectiveDate = VALUES(EffectiveDate)",
            staffId, base, overtimeRate, allowance, effectiveDate);
    }

    public List<Map<String, Object>> listPayroll(int month, int year) throws SQLException {
        return Database.query(
            "SELECT pr.PayrollID, pr.StaffID, st.Name AS StaffName, pr.PayrollMonth, pr.PayrollYear, " +
            "pr.BasicPay, pr.OvertimePay, pr.Allowances, pr.Deductions, pr.NetPay, pr.Status, " +
            "DATE_FORMAT(pr.GeneratedAt, '%d %b %Y, %h:%i %p') AS GeneratedAtText, m.Name AS GeneratedBy " +
            "FROM PAYROLL_RECORD pr JOIN STAFF st ON st.StaffID = pr.StaffID " +
            "JOIN MANAGEMENT m ON m.ManagementID = pr.GeneratedByManagementID " +
            "WHERE pr.PayrollMonth = ? AND pr.PayrollYear = ? ORDER BY st.Name", month, year);
    }

    public Map<String, Object> summary(int month, int year) throws SQLException {
        return Database.queryOne(
            "SELECT COUNT(*) AS Records, " +
            "COALESCE(SUM(BasicPay + OvertimePay + Allowances), 0) AS GrossPay, " +
            "COALESCE(SUM(OvertimePay), 0) AS OvertimePay, " +
            "COALESCE(SUM(Deductions), 0) AS Deductions, " +
            "COALESCE(SUM(NetPay), 0) AS NetPay, " +
            "COALESCE(SUM(Status = 'FINALISED'), 0) AS Finalised, " +
            "COALESCE(SUM(Status = 'DRAFT'), 0) AS Drafts " +
            "FROM PAYROLL_RECORD WHERE PayrollMonth = ? AND PayrollYear = ?", month, year);
    }

    public boolean hasFinalised(Connection c, int month, int year) throws SQLException {
        Map<String, Object> row = Database.queryOne(c,
            "SELECT COUNT(*) AS C FROM PAYROLL_RECORD WHERE PayrollMonth = ? AND PayrollYear = ? AND Status = 'FINALISED'", month, year);
        return row != null && ((Number) row.get("C")).intValue() > 0;
    }

    public boolean hasFinalised(int month, int year) throws SQLException {
        try (Connection c = Database.getConnection()) {
            return hasFinalised(c, month, year);
        }
    }

    public int deleteDrafts(Connection c, int month, int year) throws SQLException {
        return Database.update(c, "DELETE FROM PAYROLL_RECORD WHERE PayrollMonth = ? AND PayrollYear = ? AND Status = 'DRAFT'", month, year);
    }

    public int insertDraft(Connection c, int staffId, int managementId, int month, int year,
                           java.math.BigDecimal basic, java.math.BigDecimal overtimePay,
                           java.math.BigDecimal allowances, java.math.BigDecimal deductions,
                           java.math.BigDecimal netPay) throws SQLException {
        return Database.insert(c,
            "INSERT INTO PAYROLL_RECORD (StaffID, GeneratedByManagementID, PayrollMonth, PayrollYear, BasicPay, OvertimePay, Allowances, Deductions, NetPay, Status, GeneratedAt) " +
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'DRAFT', NOW())",
            staffId, managementId, month, year, basic, overtimePay, allowances, deductions, netPay);
    }

    public int finalise(int month, int year) throws SQLException {
        return Database.update("UPDATE PAYROLL_RECORD SET Status = 'FINALISED' WHERE PayrollMonth = ? AND PayrollYear = ? AND Status = 'DRAFT'", month, year);
    }

    public List<Map<String, Object>> activeStaffForPayroll() throws SQLException {
        return Database.query(
            "SELECT st.StaffID, st.Name AS StaffName, st.Position FROM STAFF st JOIN USER u ON u.UserID = st.UserID " +
            "WHERE u.AccountStatus = 'ACTIVE' ORDER BY st.Name");
    }

    public Map<String, Object> findSalary(int staffId) throws SQLException {
        return Database.queryOne("SELECT * FROM SALARY_PROFILE WHERE StaffID = ?", staffId);
    }
}
