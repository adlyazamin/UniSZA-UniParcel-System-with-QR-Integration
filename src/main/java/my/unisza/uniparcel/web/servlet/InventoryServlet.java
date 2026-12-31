package my.unisza.uniparcel.web.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import my.unisza.uniparcel.service.InventoryService;
import my.unisza.uniparcel.service.ParcelService;
import my.unisza.uniparcel.service.ServiceException;
import my.unisza.uniparcel.web.BaseServlet;

import java.io.IOException;

@WebServlet("/management/inventory")
public class InventoryServlet extends BaseServlet {
    private final InventoryService inventoryService = new InventoryService();
    private final ParcelService parcelService = new ParcelService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int editId = intParam(req, "edit");
        try {
            req.setAttribute("locations", inventoryService.listLocations());
            req.setAttribute("parcels", parcelService.listForAssignment());
            req.setAttribute("parcelCounts", parcelService.counts());
            req.setAttribute("stats", inventoryService.stats());
            if (editId > 0) {
                req.setAttribute("editLocation", inventoryService.findLocation(editId));
            }
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
        }
        view(req, resp, "management/inventory");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = param(req, "action");
        try {
            if ("saveLocation".equals(action)) {
                int id = intParam(req, "locationId");
                inventoryService.saveLocation(id, param(req, "locationCode"), param(req, "zone"), param(req, "shelf"),
                    intParam(req, "capacity"), param(req, "notes"));
                flashSuccess(req, "Storage location saved.");
            } else if ("assignParcel".equals(action)) {
                inventoryService.assignParcel(intParam(req, "parcelId"), intParam(req, "locationId"));
                flashSuccess(req, "Parcel storage location updated.");
            } else {
                flashError(req, "Unknown inventory action.");
            }
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
        }
        redirect(req, resp, "/management/inventory");
    }
}
