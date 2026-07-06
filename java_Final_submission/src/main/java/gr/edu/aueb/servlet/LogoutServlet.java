package gr.edu.aueb.servlet;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

// Servlet aposyndesis: katastrefei to session kai gyrnaei stin arxiki
@WebServlet("/LogoutServlet")
public class LogoutServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 1. Akyrosi tou session an yparxei
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        // 2. No-cache headers gia na min krata o browser tin apantisi
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);
        // 3. Epistrofi stin arxiki selida
        response.sendRedirect("index.jsp");
    }
}
