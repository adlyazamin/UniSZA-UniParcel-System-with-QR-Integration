package my.unisza.uniparcel.web.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import my.unisza.uniparcel.service.AnnouncementService;
import my.unisza.uniparcel.service.AttendanceService;
import my.unisza.uniparcel.service.ParcelService;
import my.unisza.uniparcel.service.PayrollService;
import my.unisza.uniparcel.service.ServiceException;
import my.unisza.uniparcel.web.BaseServlet;

import java.io.IOException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/management/dashboard")
public class ManagementDashboardServlet extends BaseServlet {
    private final ParcelService parcelService = new ParcelService();
    private final AttendanceService attendanceService = new AttendanceService();
    private final PayrollService payrollService = new PayrollService();
    private final AnnouncementService announcementService = new AnnouncementService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            Map<String, Object> counts = parcelService.counts();
            req.setAttribute("counts", counts);
            req.setAttribute("days", parcelService.last7Days());
            req.setAttribute("zones", parcelService.zoneUsage());
            req.setAttribute("recentAttendance", attendanceService.recentForDashboard(4));
            Map<String, Object> payroll = payrollService.dashboardSnapshot();
            req.setAttribute("payrollSnapshot", payroll);

            List<Map<String, String>> actions = new ArrayList<>();
            int unassigned = counts.get("Unassigned") == null ? 0 : ((Number) counts.get("Unassigned")).intValue();
            if (unassigned > 0) {
                actions.add(action(unassigned + " parcel" + (unassigned == 1 ? "" : "s") + " not yet assigned", "Open inventory", "/management/inventory"));
            }
            int drafts = payroll.get("Drafts") == null ? 0 : ((Number) payroll.get("Drafts")).intValue();
            if (drafts > 0) {
                actions.add(action("Payroll draft ready for review", "Open payroll", "/management/payroll"));
            } else if (((Number) payroll.get("Finalised")).intValue() == 0) {
                actions.add(action("December payroll not generated yet", "Open payroll", "/management/payroll"));
            }
            long draftNotices = announcementService.listAll().stream().filter(a -> "DRAFT".equals(a.get("Status"))).count();
            if (draftNotices > 0) {
                actions.add(action(draftNotices + " announcement" + (draftNotices == 1 ? "" : "s") + " saved as draft", "Open announcements", "/management/announcements"));
            }
            req.setAttribute("pendingActions", actions);
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
        }
        view(req, resp, "management/dashboard");
    }

    private Map<String, String> action(String title, String linkText, String link) {
        Map<String, String> m = new LinkedHashMap<>();
        m.put("title", title);
        m.put("linkText", linkText);
        m.put("link", link);
        return m;
    }
}
