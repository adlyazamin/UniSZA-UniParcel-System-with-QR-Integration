package my.unisza.uniparcel.web.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import my.unisza.uniparcel.dao.UserDAO;
import my.unisza.uniparcel.model.User;
import my.unisza.uniparcel.service.ParcelService;
import my.unisza.uniparcel.service.ServiceException;
import my.unisza.uniparcel.util.Formats;
import my.unisza.uniparcel.web.BaseServlet;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;

@WebServlet("/staff/parcels/new")
public class RegisterParcelServlet extends BaseServlet {
    private final ParcelService parcelService = new ParcelService();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        loadStudents(req);
        req.setAttribute("arrivalDate", todayText());
        view(req, resp, "staff/register-parcel");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User u = user(req);
        String tracking = param(req, "trackingNo");
        int studentId = intParam(req, "studentId");
        String courier = param(req, "courier");
        String arrival = param(req, "arrivalDate");
        try {
            LocalDate arrivalDate = Formats.parseDate(arrival);
            parcelService.registerParcel(tracking, studentId, u.getProfileId(), courier, arrivalDate);
            flashSuccess(req, "Parcel " + tracking.toUpperCase() + " registered with status Arrived.");
            redirect(req, resp, "/staff/dashboard");
        } catch (ServiceException | IllegalArgumentException e) {
            req.setAttribute("error", e.getMessage());
            req.setAttribute("trackingNo", tracking);
            req.setAttribute("studentId", studentId);
            req.setAttribute("courier", courier);
            req.setAttribute("arrivalDate", arrival);
            loadStudents(req);
            view(req, resp, "staff/register-parcel");
        }
    }

    private void loadStudents(HttpServletRequest req) {
        try {
            req.setAttribute("students", userDAO.allStudents());
        } catch (SQLException e) {
            flashError(req, "Unable to load student list.");
        }
    }
}
