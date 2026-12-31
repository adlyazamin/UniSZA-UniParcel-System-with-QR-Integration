package my.unisza.uniparcel.web.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import my.unisza.uniparcel.service.ParcelService;
import my.unisza.uniparcel.service.ServiceException;
import my.unisza.uniparcel.web.BaseServlet;

import java.io.IOException;

@WebServlet("/staff/parcels/status")
public class ParcelStatusServlet extends BaseServlet {
    private final ParcelService parcelService = new ParcelService();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int parcelId = intParam(req, "parcelId");
        String action = param(req, "action");
        try {
            if ("ready".equals(action)) {
                parcelService.markReady(parcelId);
                flashSuccess(req, "Parcel marked Ready for collection.");
            } else {
                flashError(req, "Unknown parcel action.");
            }
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
        }
        redirect(req, resp, "/staff/dashboard");
    }
}
