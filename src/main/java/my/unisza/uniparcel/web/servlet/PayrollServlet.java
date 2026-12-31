package my.unisza.uniparcel.web.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import my.unisza.uniparcel.model.User;
import my.unisza.uniparcel.service.PayrollService;
import my.unisza.uniparcel.service.ServiceException;
import my.unisza.uniparcel.util.Formats;
import my.unisza.uniparcel.web.BaseServlet;

import java.io.IOException;
import java.time.YearMonth;

@WebServlet("/management/payroll")
public class PayrollServlet extends BaseServlet {
    private final PayrollService payrollService = new PayrollService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        YearMonth month = monthParam(req, "month", YearMonth.now());
        try {
            req.setAttribute("month", month.toString());
            req.setAttribute("monthLabel", Formats.monthLabel(month.toString()));
            req.setAttribute("monthValue", month.getMonthValue());
            req.setAttribute("yearValue", month.getYear());
            req.setAttribute("summary", payrollService.summary(month.getMonthValue(), month.getYear()));
            req.setAttribute("payroll", payrollService.listPayroll(month.getMonthValue(), month.getYear()));
            req.setAttribute("staffSalary", payrollService.listStaffWithSalary());
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
        }
        view(req, resp, "management/payroll");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User u = user(req);
        int month = intParam(req, "monthValue");
        int year = intParam(req, "yearValue");
        String action = param(req, "action");
        try {
            if ("generate".equals(action)) {
                int count = payrollService.generate(month, year, u.getProfileId());
                flashSuccess(req, "Payroll draft generated for " + count + " staff member(s). Review before finalising.");
            } else if ("finalise".equals(action)) {
                int count = payrollService.finalise(month, year);
                flashSuccess(req, "Payroll finalised and locked for " + count + " staff member(s).");
            } else {
                flashError(req, "Unknown payroll action.");
            }
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
        }
        String ym = String.format("%04d-%02d", year, month);
        redirect(req, resp, "/management/payroll?month=" + ym);
    }
}
