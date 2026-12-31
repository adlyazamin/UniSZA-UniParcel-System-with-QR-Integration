package my.unisza.uniparcel.web.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import my.unisza.uniparcel.model.User;
import my.unisza.uniparcel.service.AnnouncementService;
import my.unisza.uniparcel.service.ServiceException;
import my.unisza.uniparcel.web.BaseServlet;

import java.io.IOException;

@WebServlet("/notices")
public class NoticesServlet extends BaseServlet {
    private final AnnouncementService announcementService = new AnnouncementService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User u = user(req);
        try {
            req.setAttribute("notices", announcementService.listForRole(u.getRole()));
            req.setAttribute("backPath", u.getDashboardPath());
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
        }
        view(req, resp, "notices");
    }
}
