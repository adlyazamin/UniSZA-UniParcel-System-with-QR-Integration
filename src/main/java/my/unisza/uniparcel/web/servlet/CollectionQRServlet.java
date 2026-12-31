package my.unisza.uniparcel.web.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import my.unisza.uniparcel.model.User;
import my.unisza.uniparcel.service.QRService;
import my.unisza.uniparcel.service.ServiceException;
import my.unisza.uniparcel.web.BaseServlet;

import java.io.IOException;
import java.util.Map;

@WebServlet("/student/qr")
public class CollectionQRServlet extends BaseServlet {
    private final QRService qrService = new QRService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User u = user(req);
        try {
            Map<String, Object> active = qrService.getActiveForStudent(u.getProfileId());
            if (active == null) {
                flashError(req, "You do not have an active collection QR. Select one or more Ready parcels first.");
                redirect(req, resp, "/student/select");
                return;
            }
            req.setAttribute("tx", active.get("tx"));
            req.setAttribute("items", active.get("items"));
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
            redirect(req, resp, "/student/dashboard");
            return;
        }
        view(req, resp, "student/qr");
    }
}
