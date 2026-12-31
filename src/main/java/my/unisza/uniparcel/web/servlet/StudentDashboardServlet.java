package my.unisza.uniparcel.web.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import my.unisza.uniparcel.model.User;
import my.unisza.uniparcel.service.AnnouncementService;
import my.unisza.uniparcel.service.ParcelService;
import my.unisza.uniparcel.service.QRService;
import my.unisza.uniparcel.service.ServiceException;
import my.unisza.uniparcel.web.BaseServlet;

import java.io.IOException;
import java.util.List;
import java.util.Map;

@WebServlet("/student/dashboard")
public class StudentDashboardServlet extends BaseServlet {
    private final ParcelService parcelService = new ParcelService();
    private final AnnouncementService announcementService = new AnnouncementService();
    private final QRService qrService = new QRService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User u = user(req);
        try {
            List<Map<String, Object>> parcels = parcelService.listForStudent(u.getProfileId());
            req.setAttribute("parcels", parcels);
            long ready = parcels.stream().filter(p -> "READY".equals(p.get("ParcelStatus"))).count();
            req.setAttribute("readyCount", ready);
            req.setAttribute("totalCount", parcels.size());
            req.setAttribute("announcements", announcementService.listForRole("STUDENT"));
            req.setAttribute("activeQr", qrService.getActiveForStudent(u.getProfileId()) != null);
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
        }
        view(req, resp, "student/dashboard");
    }
}
