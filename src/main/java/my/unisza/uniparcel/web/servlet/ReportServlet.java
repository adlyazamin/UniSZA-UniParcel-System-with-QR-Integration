package my.unisza.uniparcel.web.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import my.unisza.uniparcel.service.ReportService;
import my.unisza.uniparcel.service.ServiceException;
import my.unisza.uniparcel.util.Formats;
import my.unisza.uniparcel.web.BaseServlet;

import java.io.IOException;
import java.time.LocalDate;
import java.time.YearMonth;

@WebServlet("/management/reports")
public class ReportServlet extends BaseServlet {
    private final ReportService reportService = new ReportService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String type = param(req, "type", "parcel").toLowerCase();
        if (!type.equals("parcel") && !type.equals("attendance") && !type.equals("payroll")) type = "parcel";
        YearMonth now = YearMonth.now();
        String fromRaw = param(req, "from", now.atDay(1).toString());
        String toRaw = param(req, "to", LocalDate.now().toString());
        req.setAttribute("type", type);
        req.setAttribute("from", fromRaw);
        req.setAttribute("to", toRaw);
        try {
            LocalDate from = Formats.parseDate(fromRaw);
            LocalDate to = Formats.parseDate(toRaw);
            req.setAttribute("report", reportService.generate(type, from, to));
        } catch (ServiceException | IllegalArgumentException e) {
            req.setAttribute("reportError", e.getMessage());
        }
        view(req, resp, "management/reports");
    }
}
