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

@WebServlet("/staff/scan")
public class VerifyCollectionServlet extends BaseServlet {
    private final QRService qrService = new QRService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String code = param(req, "code");
        if (!code.isEmpty()) {
            try {
                Map<String, Object> result = qrService.findByCode(code);
                req.setAttribute("verification", result);
                req.setAttribute("scannedCode", code.toUpperCase());
            } catch (ServiceException e) {
                req.setAttribute("scanError", e.getMessage());
                req.setAttribute("scannedCode", code.toUpperCase());
            }
        }
        view(req, resp, "staff/scan");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User u = user(req);
        int txId = intParam(req, "transactionId");
        String check = param(req, "confirmCheck");
        if (!"yes".equals(check)) {
            flashError(req, "Tick the confirmation box after checking the student ID and parcels.");
            redirect(req, resp, "/staff/scan");
            return;
        }
        try {
            Map<String, Object> result = qrService.confirmCollection(txId, u.getProfileId());
            flashSuccess(req, "Collection confirmed for " + result.get("parcelCount") + " parcel(s). Transaction recorded and parcels marked Collected.");
            redirect(req, resp, "/staff/dashboard");
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
            redirect(req, resp, "/staff/scan");
        }
    }
}
