package my.unisza.uniparcel.web.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import my.unisza.uniparcel.service.AnnouncementService;
import my.unisza.uniparcel.service.ParcelService;
import my.unisza.uniparcel.service.ServiceException;
import my.unisza.uniparcel.web.BaseServlet;

import java.io.IOException;

@WebServlet("/staff/dashboard")
public class StaffDashboardServlet extends BaseServlet {
    private final ParcelService parcelService = new ParcelService();
    private final AnnouncementService announcementService = new AnnouncementService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("counts", parcelService.counts());
            req.setAttribute("recent", parcelService.recentParcels(8));
            req.setAttribute("announcements", announcementService.listForRole("STAFF"));
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
        }
        view(req, resp, "staff/dashboard");
    }
}
