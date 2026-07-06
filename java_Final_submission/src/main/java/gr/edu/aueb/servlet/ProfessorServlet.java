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
import mainpackage.Students;
import mainpackage.Grades;

// Servlet kathigiti: provoli mathimaton/vathmon kai kataxorisi neas vathmologias
@WebServlet("/ProfessorServlet")
public class ProfessorServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);

        // 1. Elegxos asfaleias: prepei na yparxei syndedemenos kathigitis
        if (session == null || session.getAttribute("loggedUser") == null || !(session.getAttribute("loggedUser") instanceof Professors)) {
            response.sendRedirect("index.jsp");
            return;
        }

        // 2. No-cache headers: meta to logout, to "piso" den prepei na deixnei to dashboard
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        Professors prof = (Professors) session.getAttribute("loggedUser");
        int profId = prof.getId();

        List<Courses> myCourses = new ArrayList<>();
        List<Grades> existingGrades = new ArrayList<>();

        Connection conn = null; PreparedStatement ps = null; ResultSet rs = null;

        try {
            conn = DBconnection.getConnection();

            // 3. Anaktisi ton mathimaton pou didaskei o kathigitis
            ps = conn.prepareStatement("SELECT course_code, title FROM courses WHERE professor_id = ?");
            ps.setInt(1, profId);
            rs = ps.executeQuery();
            while (rs.next()) {
                Courses course = new Courses();
                course.setCourseId(rs.getString("course_code"));
                course.setCourseName(rs.getString("title"));
                myCourses.add(course);
            }
            rs.close(); ps.close();

            // 4. Anaktisi ton vathmon pou exoun idi kataxorithei sta mathimata tou
            String gradeQuery = "SELECT g.course_code, c.title, u.name, u.surname, g.grade FROM grades g " +
                                "JOIN courses c ON g.course_code = c.course_code " +
                                "JOIN users u ON g.student_id = u.id WHERE c.professor_id = ?";
            ps = conn.prepareStatement(gradeQuery);
            ps.setInt(1, profId);
            rs = ps.executeQuery();
            while (rs.next()) {
                // Gia kathe vathmo: mathima + foititis + timi
                Courses crs = new Courses();
                crs.setCourseId(rs.getString("course_code"));
                crs.setCourseName(rs.getString("title"));

                Students st = new Students();
                st.setName(rs.getString("name"));
                st.setSurname(rs.getString("surname"));

                Grades gradeRecord = new Grades();
                gradeRecord.setCourse(crs);
                gradeRecord.setStudent(st);
                gradeRecord.setGrade(rs.getDouble("grade"));

                existingGrades.add(gradeRecord);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            // Kleisimo poron JDBC
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }

        // 5. Prowthisi dedomenon sto JSP: mathimata sto session, vathmoi sto request
        session.setAttribute("myCourses", myCourses);
        request.setAttribute("existingGrades", existingGrades);

        request.getRequestDispatcher("professor_dashboard.jsp").forward(request, response);
        return;
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);

        // 1. Elegxos asfaleias: prepei na yparxei syndedemenos kathigitis
        if (session == null || session.getAttribute("loggedUser") == null || !(session.getAttribute("loggedUser") instanceof Professors)) {
            response.sendRedirect("index.jsp");
            return;
        }

        String action = request.getParameter("action");
        if ("submitGrade".equals(action)) {
            // 2. Lipsi stoixeion apo ti forma: mathima, A.M. foititi, vathmos
            String courseCode = request.getParameter("courseCode");
            String studentRegStr = request.getParameter("studentReg");
            String gradeStr = request.getParameter("grade");

            if (courseCode != null && studentRegStr != null && gradeStr != null) {
                Connection conn = null; PreparedStatement ps = null; ResultSet rs = null;
                try {
                    conn = DBconnection.getConnection();
                    conn.setAutoCommit(true);

                    // 3. Elegxos oti o A.M. antistoixei se pragmatiko foititi
                    ps = conn.prepareStatement("SELECT id FROM users WHERE id = ? AND role = 'student'");
                    ps.setInt(1, Integer.parseInt(studentRegStr.trim()));
                    rs = ps.executeQuery();

                    if (rs.next()) {
                        int studentDbId = rs.getInt("id");
                        rs.close(); ps.close();

                        // 4. Validation vathmou: epitrepontai mono times 0 eos 10
                        double gradeValue = Double.parseDouble(gradeStr.trim());
                        if (gradeValue < 0.0 || gradeValue > 10.0) {
                            session.setAttribute("errorMessage", "Μη έγκυρος βαθμός: επιτρέπονται μόνο τιμές από 0 έως 10.");
                            response.sendRedirect("ProfessorServlet");
                            return;
                        }

                        // 5. Apothikeysi: neos vathmos i enimerosi an yparxei idi
                        String query = "INSERT INTO grades (student_id, course_code, grade) VALUES (?, ?, ?) " +
                                       "ON DUPLICATE KEY UPDATE grade = ?";
                        ps = conn.prepareStatement(query);
                        ps.setInt(1, studentDbId);
                        ps.setString(2, courseCode.trim());
                        ps.setDouble(3, gradeValue);
                        ps.setDouble(4, gradeValue);
                        ps.executeUpdate();

                        session.setAttribute("successMessage", "Ο βαθμός καταχωρήθηκε με επιτυχία!");
                    } else {
                        session.setAttribute("errorMessage", "Ο φοιτητής δεν βρέθηκε.");
                    }
                } catch (Exception e) {
                    session.setAttribute("errorMessage", "Σφάλμα κατά την αποθήκευση του βαθμού.");
                    e.printStackTrace();
                } finally {
                    // Kleisimo poron JDBC
                    try { if (rs != null) rs.close(); } catch (Exception e) {}
                    try { if (ps != null) ps.close(); } catch (Exception e) {}
                    try { if (conn != null) conn.close(); } catch (Exception e) {}
                }
            }
        }
        // 6. PRG pattern: redirect meta to POST wste to refresh na min ksanaypovalei ton vathmo
        response.sendRedirect("ProfessorServlet");
    }
}
