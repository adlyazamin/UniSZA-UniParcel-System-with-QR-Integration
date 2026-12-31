package my.unisza.uniparcel.service;

import com.lowagie.text.Document;
import com.lowagie.text.Element;
import com.lowagie.text.Font;
import com.lowagie.text.FontFactory;
import com.lowagie.text.PageSize;
import com.lowagie.text.Paragraph;
import com.lowagie.text.Phrase;
import com.lowagie.text.pdf.PdfPCell;
import com.lowagie.text.pdf.PdfPTable;
import com.lowagie.text.pdf.PdfWriter;
import my.unisza.uniparcel.dao.ReportDAO;
import my.unisza.uniparcel.util.Formats;

import java.awt.Color;
import java.io.ByteArrayOutputStream;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class ReportService {
    private final ReportDAO reportDAO = new ReportDAO();

    public Map<String, Object> generate(String type, LocalDate from, LocalDate to) throws ServiceException {
        if (from == null || to == null) throw new ServiceException("From date and to date are required.");
        if (from.isAfter(to)) throw new ServiceException("From date must not be after the to date.");
        String t = type == null ? "parcel" : type.trim().toLowerCase();
        if (!t.equals("parcel") && !t.equals("attendance") && !t.equals("payroll")) {
            throw new ServiceException("Invalid report type.");
        }
        try {
            List<String> headers = new ArrayList<>();
            List<List<String>> rows = new ArrayList<>();
            String title;
            String summary;
            if (t.equals("parcel")) {
                title = "Parcel and Collection Report";
                headers = Arrays.asList("Date", "Transaction", "Student", "Parcels", "Collected By", "Status");
                for (Map<String, Object> r : reportDAO.parcelReport(from, to)) {
                    rows.add(Arrays.asList(
                        Formats.safe(r.get("DateText")), Formats.safe(r.get("TransactionCode")),
                        Formats.safe(r.get("Student")), Formats.safe(r.get("Parcels")),
                        Formats.safe(r.get("CollectedBy")), Formats.safe(r.get("Status"))));
                }
                summary = rows.size() + " collection transaction" + (rows.size() == 1 ? "" : "s");
            } else if (t.equals("attendance")) {
                title = "Attendance Report";
                headers = Arrays.asList("Date", "Staff", "Clock In", "Clock Out", "Status", "Overtime (h)", "Recorded By");
                double totalOt = 0;
                for (Map<String, Object> r : reportDAO.attendanceReport(from, to)) {
                    double ot = r.get("OvertimeHours") == null ? 0 : ((Number) r.get("OvertimeHours")).doubleValue();
                    totalOt += ot;
                    rows.add(Arrays.asList(
                        Formats.safe(r.get("DateText")), Formats.safe(r.get("StaffName")),
                        Formats.safe(r.get("ClockInText")), Formats.safe(r.get("ClockOutText")),
                        Formats.safe(r.get("Status")), String.format("%.2f", ot), Formats.safe(r.get("RecordedBy"))));
                }
                summary = rows.size() + " attendance record" + (rows.size() == 1 ? "" : "s") + " | Total overtime: " + String.format("%.2f", totalOt) + " h";
            } else {
                title = "Payroll Report";
                headers = Arrays.asList("Month", "Staff", "Basic (RM)", "Overtime (RM)", "Allowances (RM)", "Deductions (RM)", "Net Pay (RM)", "Status");
                java.math.BigDecimal totalNet = java.math.BigDecimal.ZERO;
                for (Map<String, Object> r : reportDAO.payrollReport(from, to)) {
                    totalNet = totalNet.add(Formats.decimal(r.get("NetPay")));
                    rows.add(Arrays.asList(
                        Formats.safe(r.get("MonthText")), Formats.safe(r.get("StaffName")),
                        Formats.money(r.get("BasicPay")), Formats.money(r.get("OvertimePay")),
                        Formats.money(r.get("Allowances")), Formats.money(r.get("Deductions")),
                        Formats.money(r.get("NetPay")), Formats.safe(r.get("Status"))));
                }
                summary = rows.size() + " payroll record" + (rows.size() == 1 ? "" : "s") + " | Total net pay: RM " + Formats.money(totalNet);
            }
            Map<String, Object> out = new LinkedHashMap<>();
            out.put("type", t);
            out.put("title", title);
            out.put("from", from);
            out.put("to", to);
            out.put("fromText", from.toString());
            out.put("toText", to.toString());
            out.put("headers", headers);
            out.put("rows", rows);
            out.put("rowCount", rows.size());
            out.put("summary", summary);
            return out;
        } catch (SQLException e) {
            throw new ServiceException("Unable to generate report. Check the database connection.");
        }
    }

    public byte[] exportPdf(Map<String, Object> report) throws ServiceException {
        try {
            Document document = new Document(PageSize.A4.rotate(), 24, 24, 24, 24);
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            PdfWriter.getInstance(document, out);
            document.open();

            Font titleFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 16, Color.BLACK);
            Font subFont = FontFactory.getFont(FontFactory.HELVETICA, 9, Color.DARK_GRAY);
            Font headerFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 8, Color.BLACK);
            Font cellFont = FontFactory.getFont(FontFactory.HELVETICA, 8, Color.BLACK);

            Paragraph title = new Paragraph("UniParcel System with QR Integration", titleFont);
            title.setAlignment(Element.ALIGN_CENTER);
            document.add(title);
            Paragraph name = new Paragraph(String.valueOf(report.get("title")), FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12));
            name.setAlignment(Element.ALIGN_CENTER);
            name.setSpacingBefore(6);
            document.add(name);
            Paragraph period = new Paragraph("Period: " + report.get("from") + " to " + report.get("to") + "    |    " + report.get("summary"), subFont);
            period.setAlignment(Element.ALIGN_CENTER);
            period.setSpacingAfter(10);
            document.add(period);

            @SuppressWarnings("unchecked")
            List<String> headers = (List<String>) report.get("headers");
            @SuppressWarnings("unchecked")
            List<List<String>> rows = (List<List<String>>) report.get("rows");

            PdfPTable table = new PdfPTable(headers.size());
            table.setWidthPercentage(100);
            for (String h : headers) {
                PdfPCell cell = new PdfPCell(new Phrase(h, headerFont));
                cell.setBackgroundColor(new Color(220, 230, 242));
                cell.setPadding(5);
                table.addCell(cell);
            }
            if (rows.isEmpty()) {
                PdfPCell empty = new PdfPCell(new Phrase("No records found for the selected period.", cellFont));
                empty.setColspan(headers.size());
                empty.setPadding(8);
                table.addCell(empty);
            } else {
                for (List<String> row : rows) {
                    for (String val : row) {
                        PdfPCell cell = new PdfPCell(new Phrase(val == null ? "" : val, cellFont));
                        cell.setPadding(4);
                        table.addCell(cell);
                    }
                }
            }
            document.add(table);
            Paragraph footer = new Paragraph("Generated by UniParcel prototype on " + java.time.LocalDateTime.now().format(java.time.format.DateTimeFormatter.ofPattern("dd MMM yyyy, HH:mm")), subFont);
            footer.setSpacingBefore(10);
            document.add(footer);
            document.close();
            return out.toByteArray();
        } catch (Exception e) {
            throw new ServiceException("Unable to create PDF report.");
        }
    }
}
