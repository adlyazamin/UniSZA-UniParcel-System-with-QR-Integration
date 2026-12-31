package my.unisza.uniparcel.web.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import my.unisza.uniparcel.service.QRService;
import my.unisza.uniparcel.service.ServiceException;
import my.unisza.uniparcel.web.BaseServlet;

import java.io.IOException;

@WebServlet("/qr-image")
public class QRImageServlet extends BaseServlet {
    private final QRService qrService = new QRService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String token = param(req, "token");
        try {
            // Confirm the token exists before drawing an image for it.
            qrService.findByCode(token);
            byte[] png = qrService.qrPng(token.toUpperCase(), 320);
            resp.setContentType("image/png");
            resp.setHeader("Cache-Control", "no-store");
            resp.setContentLength(png.length);
            resp.getOutputStream().write(png);
        } catch (ServiceException e) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }
}
