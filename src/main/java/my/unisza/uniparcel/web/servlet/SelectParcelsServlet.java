package my.unisza.uniparcel.web.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import my.unisza.uniparcel.model.User;
import my.unisza.uniparcel.service.ParcelService;
import my.unisza.uniparcel.service.QRService;
import my.unisza.uniparcel.service.ServiceException;
import my.unisza.uniparcel.web.BaseServlet;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/student/select")
public class SelectParcelsServlet extends BaseServlet {
    private final ParcelService parcelService = new ParcelService();
    private final QRService qrService = new QRService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User u = user(req);
        try {
            req.setAttribute("readyParcels", parcelService.listReadyForStudent(u.getProfileId()));
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
        }
        view(req, resp, "student/select");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User u = user(req);
        String[] values = req.getParameterValues("parcelIds");
        List<Integer> ids = new ArrayList<>();
        if (values != null) {
            for (String v : values) {
                try {
                    ids.add(Integer.parseInt(v));
                } catch (NumberFormatException ignored) {
                }
            }
        }
        try {
            qrService.generateForStudent(u.getProfileId(), ids);
            flashSuccess(req, "Collection QR generated. Show it to UniParcel staff when you are ready to collect.");
            redirect(req, resp, "/student/qr");
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
            redirect(req, resp, "/student/select");
        }
    }
}
