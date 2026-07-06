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
import mainpackage.Grades;
import mainpackage.Students;

// Servlet foititi: fernei tous vathmous tou apo ti vasi kai tous stelnei sto dashboard
@WebServlet("/StudentServlet")
public class StudentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);

        // 1. Elegxos asfaleias: prepei na yparxei syndedemenos foititis
        if (session == null || session.getAttribute("loggedUser") == null || !(session.getAttribute("loggedUser") instanceof Students)) {
            response.sendRedirect("index.jsp");
            return;
        }

        // 2. No-cache headers: meta to logout, to "piso" den prepei na deixnei to dashboard
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        Students student = (Students) session.getAttribute("loggedUser");
        int studentId = student.getId();

        List<Grades> studentGrades = new ArrayList<>();
        Connection conn = null; PreparedStatement ps = null; ResultSet rs = null;

        try {
            conn = DBconnection.getConnection();

            // 3. Query: vathmoi tou foititi mazi me titlo kai examino mathimatos
            String query = "SELECT g.course_code, c.title, c.semester, g.grade FROM grades g " +
                           "JOIN courses c ON g.course_code = c.course_code " +
                           "WHERE g.student_id = ? ORDER BY c.semester, c.course_code";

            ps = conn.prepareStatement(query);
            ps.setInt(1, studentId);
            rs = ps.executeQuery();

            // 4. Gia kathe grammi: dimiourgia antikeimenon Courses + Grades
            while (rs.next()) {
                Courses course = new Courses();
                course.setCourseId(rs.getString("course_code"));
                course.setCourseName(rs.getString("title"));
                course.setSemester(rs.getInt("semester"));

                Grades gradeRecord = new Grades();
                gradeRecord.setCourse(course);
                gradeRecord.setStudent(student);
                gradeRecord.setGrade(rs.getDouble("grade"));

                studentGrades.add(gradeRecord);
            }

            // 5. Prowthisi tis listas sto JSP (attribute "studentGrades")
            request.setAttribute("studentGrades", studentGrades);

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            // Kleisimo poron JDBC
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }

        // 6. Forward sto dashboard tou foititi
        request.getRequestDispatcher("student_dashboard.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // To POST exei tin idia symperifora me to GET
        doGet(request, response);
    }
}
