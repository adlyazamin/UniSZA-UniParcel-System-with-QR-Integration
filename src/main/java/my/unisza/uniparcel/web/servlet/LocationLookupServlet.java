package my.unisza.uniparcel.web.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import my.unisza.uniparcel.service.ParcelService;
import my.unisza.uniparcel.service.ServiceException;
import my.unisza.uniparcel.web.BaseServlet;

import java.io.IOException;

@WebServlet("/staff/lookup")
public class LocationLookupServlet extends BaseServlet {
    private final ParcelService parcelService = new ParcelService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String tracking = param(req, "tracking");
        req.setAttribute("tracking", tracking);
        if (!tracking.isEmpty()) {
            try {
                req.setAttribute("parcel", parcelService.findByTracking(tracking));
            } catch (ServiceException e) {
                req.setAttribute("error", e.getMessage());
            }
        }
        view(req, resp, "staff/lookup");
    }
}
