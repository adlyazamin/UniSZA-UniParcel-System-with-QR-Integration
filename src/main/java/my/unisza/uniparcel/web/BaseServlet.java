package my.unisza.uniparcel.web;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import my.unisza.uniparcel.model.User;
import my.unisza.uniparcel.util.Formats;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;

public abstract class BaseServlet extends HttpServlet {
    protected User user(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return s == null ? null : (User) s.getAttribute("user");
    }

    protected void view(HttpServletRequest req, HttpServletResponse resp, String jsp) throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/views/" + jsp + ".jsp").forward(req, resp);
    }

    protected void redirect(HttpServletRequest req, HttpServletResponse resp, String path) throws IOException {
        resp.sendRedirect(req.getContextPath() + path);
    }

    protected void flashSuccess(HttpServletRequest req, String msg) {
        req.getSession(true).setAttribute("flashSuccess", msg);
    }

    protected void flashError(HttpServletRequest req, String msg) {
        req.getSession(true).setAttribute("flashError", msg);
    }

    protected String param(HttpServletRequest req, String name) {
        String v = req.getParameter(name);
        return v == null ? "" : v.trim();
    }

    protected String param(HttpServletRequest req, String name, String fallback) {
        String v = param(req, name);
        return v.isEmpty() ? fallback : v;
    }

    protected int intParam(HttpServletRequest req, String name) {
        return intParam(req, name, 0);
    }

    protected int intParam(HttpServletRequest req, String name, int fallback) {
        try {
            String v = param(req, name);
            return v.isEmpty() ? fallback : Integer.parseInt(v);
        } catch (NumberFormatException e) {
            return fallback;
        }
    }

    protected BigDecimal decimalParam(HttpServletRequest req, String name) {
        return Formats.moneyValue(param(req, name));
    }

    protected LocalDate dateParam(HttpServletRequest req, String name) {
        return Formats.parseDate(param(req, name));
    }

    protected boolean isPost(HttpServletRequest req) {
        return "POST".equalsIgnoreCase(req.getMethod());
    }

    protected java.time.YearMonth monthParam(HttpServletRequest req, String name, java.time.YearMonth fallback) {
        try {
            String v = param(req, name);
            return v.isEmpty() ? fallback : java.time.YearMonth.parse(v);
        } catch (Exception e) {
            return fallback;
        }
    }

    protected String todayText() {
        return java.time.LocalDate.now().toString();
    }
}
