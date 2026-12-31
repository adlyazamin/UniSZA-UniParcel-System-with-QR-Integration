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

@WebServlet("/management/announcements")
public class AnnouncementServlet extends BaseServlet {
    private final AnnouncementService announcementService = new AnnouncementService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int editId = intParam(req, "edit");
        try {
            req.setAttribute("announcements", announcementService.listAll());
            if (editId > 0) req.setAttribute("editAnnouncement", announcementService.findById(editId));
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
        }
        view(req, resp, "management/announcements");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User u = user(req);
        String action = param(req, "action");
        try {
            if ("save".equals(action)) {
                int id = intParam(req, "announcementId");
                String status = param(req, "status");
                announcementService.save(u.getProfileId(), id, param(req, "title"), param(req, "content"),
                    param(req, "audience"), status);
                flashSuccess(req, "PUBLISHED".equalsIgnoreCase(status) ? "Announcement published." : "Announcement saved as draft.");
            } else if ("archive".equals(action)) {
                announcementService.archive(intParam(req, "announcementId"));
                flashSuccess(req, "Announcement archived.");
            } else {
                flashError(req, "Unknown announcement action.");
            }
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
        }
        redirect(req, resp, "/management/announcements");
    }
}
