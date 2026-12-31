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
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.time.YearMonth;

@WebServlet("/management/reports/export")
public class ExportReportServlet extends BaseServlet {
    private final ReportService reportService = new ReportService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String type = param(req, "type", "parcel").toLowerCase();
        YearMonth now = YearMonth.now();
        String fromRaw = param(req, "from", now.atDay(1).toString());
        String toRaw = param(req, "to", LocalDate.now().toString());
        try {
            LocalDate from = Formats.parseDate(fromRaw);
            LocalDate to = Formats.parseDate(toRaw);
            byte[] pdf = reportService.exportPdf(reportService.generate(type, from, to));
            String filename = "UniParcel_" + type + "_Report_" + fromRaw + "_" + toRaw + ".pdf";
            resp.setContentType("application/pdf");
            resp.setHeader("Content-Disposition", "attachment; filename=\"" + filename + "\"");
            resp.setContentLength(pdf.length);
            resp.getOutputStream().write(pdf);
        } catch (ServiceException | IllegalArgumentException e) {
            flashError(req, e.getMessage());
            redirect(req, resp, "/management/reports?type=" + URLEncoder.encode(type, StandardCharsets.UTF_8)
                + "&from=" + URLEncoder.encode(fromRaw, StandardCharsets.UTF_8)
                + "&to=" + URLEncoder.encode(toRaw, StandardCharsets.UTF_8));
        }
    }
}
