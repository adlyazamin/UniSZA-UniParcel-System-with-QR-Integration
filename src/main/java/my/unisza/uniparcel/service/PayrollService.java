package my.unisza.uniparcel.service;

import my.unisza.uniparcel.config.Database;
import my.unisza.uniparcel.dao.AttendanceDAO;
import my.unisza.uniparcel.dao.PayrollDAO;
import my.unisza.uniparcel.util.Formats;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class PayrollService {
    private final PayrollDAO payrollDAO = new PayrollDAO();
    private final AttendanceDAO attendanceDAO = new AttendanceDAO();
    /** Prototype placeholder: 5% deduction from basic pay until UniParcel confirms its deduction rule. */
    private static final BigDecimal DEDUCTION_RATE = new BigDecimal("0.05");

    public List<Map<String, Object>> listStaffWithSalary() throws ServiceException {
        try {
            return payrollDAO.listStaffWithSalary();
        } catch (SQLException e) {
            throw new ServiceException("Unable to load salary profiles.");
        }
    }

    public void saveSalary(int staffId, BigDecimal baseSalary, BigDecimal overtimeRate, BigDecimal allowance, LocalDate effectiveDate) throws ServiceException {
        if (staffId <= 0) throw new ServiceException("Select a staff member.");
        if (baseSalary == null || baseSalary.signum() < 0) throw new ServiceException("Base salary must be zero or greater.");
        if (overtimeRate == null || overtimeRate.signum() < 0) throw new ServiceException("Overtime rate must be zero or greater.");
        if (allowance == null || allowance.signum() < 0) throw new ServiceException("Allowance must be zero or greater.");
        if (effectiveDate == null) throw new ServiceException("Effective date is required.");
        try {
            payrollDAO.upsertSalary(staffId, baseSalary.setScale(2, RoundingMode.HALF_UP),
                overtimeRate.setScale(2, RoundingMode.HALF_UP), allowance.setScale(2, RoundingMode.HALF_UP), effectiveDate);
        } catch (SQLException e) {
            throw new ServiceException("Unable to save salary details.");
        }
    }

    public List<Map<String, Object>> listPayroll(int month, int year) throws ServiceException {
        try {
            return payrollDAO.listPayroll(month, year);
        } catch (SQLException e) {
            throw new ServiceException("Unable to load payroll records.");
        }
    }

    public Map<String, Object> summary(int month, int year) throws ServiceException {
        try {
            return payrollDAO.summary(month, year);
        } catch (SQLException e) {
            throw new ServiceException("Unable to load payroll summary.");
        }
    }

    public int generate(int month, int year, int managementId) throws ServiceException {
        if (month < 1 || month > 12) throw new ServiceException("Payroll month must be between 1 and 12.");
        if (year < 2000 || year > 2100) throw new ServiceException("Payroll year is not valid.");
        try (Connection c = Database.getConnection()) {
            try {
                c.setAutoCommit(false);
                if (payrollDAO.hasFinalised(c, month, year)) {
                    throw new ServiceException("Payroll for this month is already finalised and cannot be regenerated.");
                }
                List<Map<String, Object>> staff = payrollDAO.activeStaffForPayroll();
                Map<Integer, Map<String, Object>> salaryByStaff = new HashMap<>();
                for (Map<String, Object> row : payrollDAO.listStaffWithSalary()) {
                    if (row.get("SalaryID") != null) salaryByStaff.put(((Number) row.get("StaffID")).intValue(), row);
                }
                Map<Integer, BigDecimal> overtimeByStaff = new HashMap<>();
                for (Map<String, Object> row : attendanceDAO.overtimeByStaffForMonth(month, year)) {
                    overtimeByStaff.put(((Number) row.get("StaffID")).intValue(), Formats.decimal(row.get("OvertimeHours")));
                }
                List<String> missingSalary = new ArrayList<>();
                List<String> missingAttendance = new ArrayList<>();
                for (Map<String, Object> s : staff) {
                    int staffId = ((Number) s.get("StaffID")).intValue();
                    if (!salaryByStaff.containsKey(staffId)) missingSalary.add((String) s.get("StaffName"));
                    if (!overtimeByStaff.containsKey(staffId)) missingAttendance.add((String) s.get("StaffName"));
                }
                if (!missingSalary.isEmpty()) {
                    throw new ServiceException("Missing salary profile for: " + String.join(", ", missingSalary) + ". Update salary details first.");
                }
                if (!missingAttendance.isEmpty()) {
                    throw new ServiceException("Missing attendance for " + month + "/" + year + ": " + String.join(", ", missingAttendance) + ". Record attendance first.");
                }
                payrollDAO.deleteDrafts(c, month, year);
                int created = 0;
                for (Map<String, Object> s : staff) {
                    int staffId = ((Number) s.get("StaffID")).intValue();
                    Map<String, Object> sal = salaryByStaff.get(staffId);
                    BigDecimal base = Formats.decimal(sal.get("BaseSalary"));
                    BigDecimal overtimeRate = Formats.decimal(sal.get("OvertimeRate"));
                    BigDecimal allowance = Formats.decimal(sal.get("Allowance"));
                    BigDecimal overtimeHours = overtimeByStaff.getOrDefault(staffId, BigDecimal.ZERO);
                    BigDecimal overtimePay = overtimeHours.multiply(overtimeRate).setScale(2, RoundingMode.HALF_UP);
                    BigDecimal deductions = base.multiply(DEDUCTION_RATE).setScale(2, RoundingMode.HALF_UP);
                    BigDecimal net = base.add(overtimePay).add(allowance).subtract(deductions).setScale(2, RoundingMode.HALF_UP);
                    payrollDAO.insertDraft(c, staffId, managementId, month, year, base.setScale(2, RoundingMode.HALF_UP),
                        overtimePay, allowance.setScale(2, RoundingMode.HALF_UP), deductions, net);
                    created++;
                }
                c.commit();
                return created;
            } catch (ServiceException | SQLException e) {
                c.rollback();
                if (e instanceof ServiceException) throw (ServiceException) e;
                throw new ServiceException("Unable to generate payroll. No payroll record was changed.");
            } finally {
                c.setAutoCommit(true);
            }
        } catch (SQLException e) {
            throw new ServiceException("Database error while generating payroll.");
        }
    }

    public int finalise(int month, int year) throws ServiceException {
        try {
            if (payrollDAO.hasFinalised(month, year)) {
                throw new ServiceException("Payroll for this month is already finalised.");
            }
            Map<String, Object> summary = payrollDAO.summary(month, year);
            int drafts = summary == null || summary.get("Drafts") == null ? 0 : ((Number) summary.get("Drafts")).intValue();
            if (drafts == 0) throw new ServiceException("No draft payroll exists. Generate payroll first.");
            int updated = payrollDAO.finalise(month, year);
            if (updated == 0) throw new ServiceException("No draft payroll was finalised.");
            return updated;
        } catch (SQLException e) {
            throw new ServiceException("Unable to finalise payroll.");
        }
    }

    public Map<String, Object> dashboardSnapshot() throws ServiceException {
        try {
            int[] period = currentPeriod();
            Map<String, Object> summary = payrollDAO.summary(period[0], period[1]);
            Map<String, Object> out = new LinkedHashMap<>();
            out.put("Label", Formats.monthLabel(period[0], period[1]));
            out.put("NetPay", summary == null ? BigDecimal.ZERO : summary.get("NetPay"));
            out.put("Drafts", summary == null ? 0 : ((Number) summary.get("Drafts")).intValue());
            out.put("Finalised", summary == null ? 0 : ((Number) summary.get("Finalised")).intValue());
            return out;
        } catch (SQLException e) {
            throw new ServiceException("Unable to load payroll snapshot.");
        }
    }

    private int[] currentPeriod() {
        LocalDate now = LocalDate.now();
        return new int[]{now.getMonthValue(), now.getYear()};
    }
}
