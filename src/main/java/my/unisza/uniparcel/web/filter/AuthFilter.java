package my.unisza.uniparcel.web.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import my.unisza.uniparcel.model.User;

import java.io.IOException;

@WebFilter("/*")
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        String path = req.getRequestURI().substring(req.getContextPath().length());
        if (path.isEmpty()) path = "/";

        // Move one-time flash messages from session to request for the JSP.
        HttpSession session = req.getSession(false);
        if (session != null) {
            Object ok = session.getAttribute("flashSuccess");
            if (ok != null) {
                req.setAttribute("flashSuccess", ok);
                session.removeAttribute("flashSuccess");
            }
            Object err = session.getAttribute("flashError");
            if (err != null) {
                req.setAttribute("flashError", err);
                session.removeAttribute("flashError");
            }
        }

        if (path.equals("/login") || path.startsWith("/assets/") || path.equals("/favicon.ico")
                || path.equals("/prototype-guide.html")) {
            chain.doFilter(request, response);
            return;
        }

        User user = session == null ? null : (User) session.getAttribute("user");
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        boolean allowed = true;
        if (path.startsWith("/student/")) allowed = user.isStudent();
        else if (path.startsWith("/staff/")) allowed = user.isStaff();
        else if (path.startsWith("/management/")) allowed = user.isManagement();
        else if (path.equals("/") || path.startsWith("/account/") || path.equals("/notices") || path.equals("/logout") || path.equals("/qr-image")) allowed = true;
        else allowed = false;

        if (!allowed) {
            if (!path.startsWith("/student/") && !path.startsWith("/staff/") && !path.startsWith("/management/")) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            } else {
                session.setAttribute("flashError", "You do not have permission to open that page.");
                resp.sendRedirect(req.getContextPath() + user.getDashboardPath());
            }
            return;
        }
        chain.doFilter(request, response);
    }
}
