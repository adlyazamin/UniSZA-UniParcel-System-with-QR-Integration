package my.unisza.uniparcel.web.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import my.unisza.uniparcel.dao.UserDAO;
import my.unisza.uniparcel.model.User;
import my.unisza.uniparcel.service.AttendanceService;
import my.unisza.uniparcel.service.ServiceException;
import my.unisza.uniparcel.util.Formats;
import my.unisza.uniparcel.web.BaseServlet;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.YearMonth;

@WebServlet("/management/attendance")
public class AttendanceServlet extends BaseServlet {
    private final AttendanceService attendanceService = new AttendanceService();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        YearMonth month = monthParam(req, "month", YearMonth.now());
        int editId = intParam(req, "edit");
        try {
            req.setAttribute("month", month.toString());
            req.setAttribute("monthLabel", Formats.monthLabel(month.toString()));
            req.setAttribute("records", attendanceService.listByMonth(month.toString()));
            req.setAttribute("stats", attendanceService.stats(month.toString()));
            req.setAttribute("staff", userDAO.allStaff());
            if (editId > 0) req.setAttribute("editRecord", attendanceService.findById(editId));
            if (req.getAttribute("workDate") == null) req.setAttribute("workDate", todayText());
        } catch (ServiceException | SQLException e) {
            flashError(req, e.getMessage());
        }
        view(req, resp, "management/attendance");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User u = user(req);
        String staffRaw = param(req, "staffId");
        int staffId = intParam(req, "staffId");
        String workDateRaw = param(req, "workDate");
        String clockInRaw = param(req, "clockIn");
        String clockOutRaw = param(req, "clockOut");
        String status = param(req, "status");
        String notes = param(req, "notes");
        try {
            LocalDate workDate = Formats.parseDate(workDateRaw);
            LocalTime clockIn = clockInRaw.isEmpty() ? null : Formats.parseTime(clockInRaw);
            LocalTime clockOut = clockOutRaw.isEmpty() ? null : Formats.parseTime(clockOutRaw);
            double ot = attendanceService.saveRecord(u.getProfileId(), staffId, workDate, clockIn, clockOut, status, notes);
            flashSuccess(req, "Attendance record saved. Overtime: " + String.format("%.2f", ot) + " h.");
            YearMonth month = YearMonth.from(workDate);
            redirect(req, resp, "/management/attendance?month=" + month);
        } catch (ServiceException | IllegalArgumentException e) {
            flashError(req, e.getMessage());
            redirect(req, resp, "/management/attendance");
        }
    }
}
