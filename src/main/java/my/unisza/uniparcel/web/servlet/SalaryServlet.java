package my.unisza.uniparcel.web.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import my.unisza.uniparcel.service.PayrollService;
import my.unisza.uniparcel.service.ServiceException;
import my.unisza.uniparcel.util.Formats;
import my.unisza.uniparcel.web.BaseServlet;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@WebServlet("/management/payroll/salary")
public class SalaryServlet extends BaseServlet {
    private final PayrollService payrollService = new PayrollService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int editStaffId = intParam(req, "edit");
        try {
            List<Map<String, Object>> rows = payrollService.listStaffWithSalary();
            req.setAttribute("staffSalary", rows);
            for (Map<String, Object> row : rows) {
                if (((Number) row.get("StaffID")).intValue() == editStaffId) {
                    req.setAttribute("editRow", row);
                    break;
                }
            }
            if (req.getAttribute("effectiveDate") == null) req.setAttribute("effectiveDate", todayText());
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
        }
        view(req, resp, "management/salary");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int staffId = intParam(req, "staffId");
        String base = param(req, "baseSalary");
        String rate = param(req, "overtimeRate");
        String allowance = param(req, "allowance");
        String effectiveDate = param(req, "effectiveDate");
        try {
            payrollService.saveSalary(staffId, Formats.moneyValue(base), Formats.moneyValue(rate),
                Formats.moneyValue(allowance), Formats.parseDate(effectiveDate));
            flashSuccess(req, "Salary details saved.");
            redirect(req, resp, "/management/payroll/salary");
        } catch (ServiceException | IllegalArgumentException e) {
            flashError(req, e.getMessage());
            redirect(req, resp, "/management/payroll/salary?edit=" + staffId);
        }
    }
}
