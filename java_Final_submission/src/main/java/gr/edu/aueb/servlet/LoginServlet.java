package gr.edu.aueb.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import gr.edu.aueb.db.DBconnection;
import gr.edu.aueb.util.PasswordUtil;
import mainpackage.Students;
import mainpackage.Professors;
import mainpackage.Secretaries;

// Servlet syndesis: elegxei ta stoixeia kai stelnei ton xristi sto dashboard tou rolou tou
@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // 1. Lipsi username / password apo ti forma tou index.jsp
        String usernameInput = request.getParameter("username");
        String passwordInput = request.getParameter("password");

        // 2. Anazitisi tou xristi sti vasi MONO me to username (PreparedStatement)
        String sql = "SELECT * FROM users WHERE username = ?";

        try (Connection conn = DBconnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, usernameInput);

            try (ResultSet rs = stmt.executeQuery()) {
                boolean authenticated = false;

                if (rs.next()) {
                    // 3. Ypologismos hash tou kodikou me to salt tou xristi kai sygkrisi me to apothikeymeno
                    String storedHash = rs.getString("password");
                    String salt = rs.getString("salt");
                    String computedHash = PasswordUtil.hashPassword(passwordInput, salt);
                    authenticated = computedHash != null && computedHash.equals(storedHash);
                }

                if (authenticated) {
                    // 4. Prostasia apo session fixation: akyrosi tou paliou session, dimiourgia neou
                    HttpSession oldSession = request.getSession(false);
                    if (oldSession != null) {
                        oldSession.invalidate();
                    }
                    HttpSession session = request.getSession(true);

                    String role = rs.getString("role");

                    // 5. Dimiourgia antikeimenou analoga me ton rolo, apothikeysi sto session
                    //    kai redirect sto antistoixo servlet (PRG: den menei POST sto istoriko)
                    if ("student".equalsIgnoreCase(role)) {
                        Students student = new Students();
                        student.setId(rs.getInt("id"));
                        student.setUsername(rs.getString("username"));
                        student.setName(rs.getString("name"));
                        student.setSurname(rs.getString("surname"));
                        student.setDepartment(rs.getString("department"));

                        session.setAttribute("loggedUser", student);
                        response.sendRedirect("StudentServlet");

                    } else if ("professor".equalsIgnoreCase(role)) {
                        Professors prof = new Professors();
                        prof.setId(rs.getInt("id"));
                        prof.setUsername(rs.getString("username"));
                        prof.setName(rs.getString("name"));
                        prof.setSurname(rs.getString("surname"));
                        prof.setDepartment(rs.getString("department"));

                        session.setAttribute("loggedUser", prof);
                        response.sendRedirect("ProfessorServlet");

                    } else if ("secretary".equalsIgnoreCase(role)) {
                        Secretaries sec = new Secretaries();
                        sec.setId(rs.getInt("id"));
                        sec.setUsername(rs.getString("username"));
                        sec.setName(rs.getString("name"));
                        sec.setSurname(rs.getString("surname"));
                        sec.setDepartment(rs.getString("department"));

                        session.setAttribute("loggedUser", sec);
                        response.sendRedirect("SecretaryServlet");
                    } else {
                        // Agnostos rolos -> epistrofi stin arxiki me minima
                        request.setAttribute("errorMessage", "Άγνωστος ρόλος χρήστη.");
                        request.getRequestDispatcher("index.jsp").forward(request, response);
                    }
                } else {
                    // 6. Lathos stoixeia -> epistrofi stin arxiki me minima lathous
                    request.setAttribute("errorMessage", "Λάθος Username ή Password!");
                    request.getRequestDispatcher("index.jsp").forward(request, response);
                }
            }
        } catch (SQLException e) {
            // Sfalma vasis -> emfanisi minimatos stin arxiki
            e.printStackTrace();
            request.setAttribute("errorMessage", "Σφάλμα βάσης: " + e.getMessage());
            request.getRequestDispatcher("index.jsp").forward(request, response);
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Amesi prosvasi sto /LoginServlet -> anakateythynsi stin arxiki selida
        response.sendRedirect("index.jsp");
    }
}
