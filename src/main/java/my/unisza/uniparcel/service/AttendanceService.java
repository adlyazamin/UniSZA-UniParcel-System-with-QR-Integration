package my.unisza.uniparcel.service;

import my.unisza.uniparcel.dao.AttendanceDAO;

import java.sql.SQLException;
import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;
import java.util.Map;

public class AttendanceService {
    private final AttendanceDAO attendanceDAO = new AttendanceDAO();

    public List<Map<String, Object>> listByMonth(String yyyyMm) throws ServiceException {
        try {
            return attendanceDAO.listByMonth(yyyyMm);
        } catch (SQLException e) {
            throw new ServiceException("Unable to load attendance records.");
        }
    }

    public Map<String, Object> findById(int id) throws ServiceException {
        try {
            return attendanceDAO.findById(id);
        } catch (SQLException e) {
            throw new ServiceException("Unable to load attendance record.");
        }
    }

    public double saveRecord(int managementId, int staffId, LocalDate workDate, LocalTime clockIn, LocalTime clockOut,
                             String status, String notes) throws ServiceException {
        if (staffId <= 0) throw new ServiceException("Please select a staff member.");
        if (workDate == null) throw new ServiceException("Work date is required.");
        String st = status == null ? "" : status.trim().toUpperCase();
        if (!st.equals("PRESENT") && !st.equals("LATE") && !st.equals("ABSENT") && !st.equals("LEAVE")) {
            throw new ServiceException("Invalid attendance status.");
        }
        double overtime = 0.0;
        LocalTime in = null;
        LocalTime out = null;
        if (st.equals("PRESENT") || st.equals("LATE")) {
            if (clockIn == null || clockOut == null) {
                throw new ServiceException("Clock-in and clock-out times are required for Present or Late records.");
            }
            if (!clockOut.isAfter(clockIn)) {
                throw new ServiceException("Clock-out time must be later than clock-in time.");
            }
            in = clockIn;
            out = clockOut;
            double hours = Duration.between(clockIn, clockOut).toMinutes() / 60.0;
            overtime = Math.max(0.0, hours - 8.0);
            overtime = Math.round(overtime * 100.0) / 100.0;
        }
        try {
            attendanceDAO.upsert(staffId, managementId, workDate, in, out, st, overtime, notes == null ? "" : notes.trim());
            return overtime;
        } catch (SQLException e) {
            throw new ServiceException("Unable to save attendance record.");
        }
    }

    public Map<String, Object> stats(String yyyyMm) throws ServiceException {
        try {
            return attendanceDAO.statsForMonth(yyyyMm);
        } catch (SQLException e) {
            throw new ServiceException("Unable to load attendance summary.");
        }
    }

    public List<Map<String, Object>> recentForDashboard(int limit) throws ServiceException {
        try {
            return attendanceDAO.recentForDashboard(limit);
        } catch (SQLException e) {
            throw new ServiceException("Unable to load recent attendance.");
        }
    }
}
