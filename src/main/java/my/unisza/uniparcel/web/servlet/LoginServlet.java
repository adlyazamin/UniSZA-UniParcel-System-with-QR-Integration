package my.unisza.uniparcel.web.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import my.unisza.uniparcel.model.User;
import my.unisza.uniparcel.service.AuthService;
import my.unisza.uniparcel.service.ServiceException;
import my.unisza.uniparcel.web.BaseServlet;

import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends BaseServlet {
    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (user(req) != null) {
            redirect(req, resp, user(req).getDashboardPath());
            return;
        }
        if ("1".equals(req.getParameter("loggedOut"))) {
            req.setAttribute("info", "You have been signed out.");
        }
        view(req, resp, "login");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String username = param(req, "username");
        String password = req.getParameter("password");
        try {
            User user = authService.login(username, password);
            HttpSession old = req.getSession(false);
            if (old != null) old.invalidate();
            HttpSession session = req.getSession(true);
            session.setAttribute("user", user);
            session.setMaxInactiveInterval(30 * 60);
            redirect(req, resp, user.getDashboardPath());
        } catch (ServiceException e) {
            req.setAttribute("error", e.getMessage());
            req.setAttribute("username", username);
            view(req, resp, "login");
        }
    }
}
