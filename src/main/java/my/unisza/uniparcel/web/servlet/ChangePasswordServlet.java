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

@WebServlet("/account/password")
public class ChangePasswordServlet extends BaseServlet {
    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        view(req, resp, "change-password");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User u = user(req);
        try {
            authService.changePassword(u.getUserId(), req.getParameter("currentPassword"),
                param(req, "newPassword"), param(req, "confirmPassword"));
            flashSuccess(req, "Password changed successfully.");
            redirect(req, resp, "/account/password");
        } catch (ServiceException e) {
            req.setAttribute("error", e.getMessage());
            view(req, resp, "change-password");
        }
    }
}
