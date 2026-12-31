package my.unisza.uniparcel.web.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import my.unisza.uniparcel.model.User;
import my.unisza.uniparcel.service.AuthService;
import my.unisza.uniparcel.service.ServiceException;
import my.unisza.uniparcel.web.BaseServlet;

import java.io.IOException;

@WebServlet("/management/users")
public class UserAccountsServlet extends BaseServlet {
    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("users", authService.listUsers());
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
        }
        view(req, resp, "management/users");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User me = user(req);
        String action = param(req, "action");
        try {
            if ("create".equals(action)) {
                String role = param(req, "role");
                String position = param(req, "position");
                String programme = param(req, "programme");
                authService.createUser(me.getUserId(), param(req, "username"), req.getParameter("password"), role,
                    param(req, "name"), param(req, "email"), param(req, "phone"), programme, position);
                flashSuccess(req, "User account created successfully.");
            } else if ("status".equals(action)) {
                int target = intParam(req, "userId");
                String status = param(req, "status");
                authService.setStatus(me.getUserId(), target, status);
                flashSuccess(req, "Account status updated.");
            } else {
                flashError(req, "Unknown action.");
            }
        } catch (ServiceException e) {
            flashError(req, e.getMessage());
        }
        redirect(req, resp, "/management/users");
    }
}
