package gr.edu.aueb.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import gr.edu.aueb.db.DBconnection;
import mainpackage.Courses;
import mainpackage.Professors;
import mainpackage.Secretaries;

// Servlet grammateias: provoli programmatos spoudon kai anathesi kathigiton se mathimata
@WebServlet("/SecretaryServlet")
public class SecretaryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);

        // 1. Elegxos asfaleias: prepei na yparxei syndedemeni grammateia
        if (session == null || session.getAttribute("loggedUser") == null || !(session.getAttribute("loggedUser") instanceof Secretaries)) {
            response.sendRedirect("index.jsp");
            return;
        }

        // 2. No-cache headers: meta to logout, to "piso" den prepei na deixnei to dashboard
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        List<Courses> coursesList = new ArrayList<>();
        List<Professors> professorsList = new ArrayList<>();

        Connection conn = null; PreparedStatement ps = null; ResultSet rs = null;

        try {
            conn = DBconnection.getConnection();

            // 3. Anaktisi olon ton mathimaton mazi me ton ypefthyno kathigiti (an yparxei)
            String courseQuery = "SELECT c.course_code, c.title, c.semester, u.name, u.surname " +
                                 "FROM courses c " +
                                 "LEFT JOIN users u ON c.professor_id = u.id " +
                                 "ORDER BY c.semester, c.course_code";

            ps = conn.prepareStatement(courseQuery);
            rs = ps.executeQuery();
            while (rs.next()) {
                Courses course = new Courses();
                course.setCourseId(rs.getString("course_code"));
                course.setCourseName(rs.getString("title"));
                course.setSemester(rs.getInt("semester"));

                // An to mathima exei kathigiti, dimiourgeitai antikeimeno gia to onoma tou
                String profName = rs.getString("name");
                String profSurname = rs.getString("surname");

                if (profName != null && profSurname != null) {
                    Professors assignedProf = new Professors();
                    assignedProf.setName(profName);
                    assignedProf.setSurname(profSurname);
                    course.setProfessor(assignedProf);
                } else {
                    course.setProfessor(null); // Den exei anatethei kathigitis
                }

                coursesList.add(course);
            }
            rs.close(); ps.close();

            // 4. Anaktisi olon ton kathigiton gia ta dropdowns anathesis
            ps = conn.prepareStatement("SELECT id, username, name, surname, department FROM users WHERE role = 'professor'");
            rs = ps.executeQuery();
            while (rs.next()) {
                Professors prof = new Professors();
                prof.setId(rs.getInt("id"));
                prof.setUsername(rs.getString("username"));
                prof.setName(rs.getString("name"));
                prof.setSurname(rs.getString("surname"));
                prof.setDepartment(rs.getString("department"));

                professorsList.add(prof);
            }

            // 5. Prowthisi ton liston sto JSP
            request.setAttribute("coursesList", coursesList);
            request.setAttribute("professorsList", professorsList);

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            // Kleisimo poron JDBC
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
        request.getRequestDispatcher("secretary_dashboard.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);

        // 1. Elegxos asfaleias: prepei na yparxei syndedemeni grammateia
        if (session == null || session.getAttribute("loggedUser") == null || !(session.getAttribute("loggedUser") instanceof Secretaries)) {
            response.sendRedirect("index.jsp");
            return;
        }

        String action = request.getParameter("action");
        if ("assign".equals(action)) {
            // 2. Lipsi stoixeion apo ti forma: kodikos mathimatos kai id kathigiti
            String courseCode = request.getParameter("courseCode");
            String professorIdStr = request.getParameter("professorId");

            if (courseCode != null && professorIdStr != null) {
                Connection conn = null; PreparedStatement ps = null;
                try {
                    conn = DBconnection.getConnection();

                    // 3. Enimerosi tou mathimatos me ton neo ypefthyno kathigiti
                    String query = "UPDATE courses SET professor_id = ? WHERE course_code = ?";
                    ps = conn.prepareStatement(query);
                    ps.setInt(1, Integer.parseInt(professorIdStr.trim()));
                    ps.setString(2, courseCode.trim());
                    ps.executeUpdate();

                    session.setAttribute("successMessage", "Η ανάθεση του καθηγητή έγινε με επιτυχία!");
                } catch (Exception e) {
                    session.setAttribute("errorMessage", "Σφάλμα κατά την ανάθεση του καθηγητή.");
                    e.printStackTrace();
                } finally {
                    // Kleisimo poron JDBC
                    try { if (ps != null) ps.close(); } catch (Exception e) {}
                    try { if (conn != null) conn.close(); } catch (Exception e) {}
                }
            }
        }
        // 4. PRG pattern: redirect meta to POST
        response.sendRedirect("SecretaryServlet");
    }
}
