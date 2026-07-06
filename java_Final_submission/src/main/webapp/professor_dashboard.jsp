<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="mainpackage.Professors" %>
<%@ page import="mainpackage.Courses" %>
<%@ page import="mainpackage.Grades" %>

<%
    // Elegxos asfaleias: an den yparxei syndedemenos kathigitis -> index
    Professors prof = (Professors) session.getAttribute("loggedUser");
    if (prof == null) {
        response.sendRedirect("index.jsp");
        return;
    }

    // Lipsi ton mathimaton tou kathigiti apo to session
    List<Courses> coursesList = (List<Courses>) session.getAttribute("myCourses");

    // Lipsi ton idi kataxorimenon vathmon apo to request (ProfessorServlet)
    List<Grades> existingGrades = (List<Grades>) request.getAttribute("existingGrades");

    // Flash messages: emfanizontai mia fora kai diagrafontai apo to session
    String successMsg = (String) session.getAttribute("successMessage");
    String errorMsg = (String) session.getAttribute("errorMessage");

    if (successMsg != null) session.removeAttribute("successMessage");
    if (errorMsg != null) session.removeAttribute("errorMessage");

    // Statistika gia tis kartes tou dashboard
    int courseCount = (coursesList != null) ? coursesList.size() : 0;
    int gradeCount = (existingGrades != null) ? existingGrades.size() : 0;
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Portal Καθηγητή</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>

<div class="app">

<!-- Sidebar me ta stoixeia tou kathigiti -->
<aside class="sidebar">
    <div class="avatar"><%= prof.getName().substring(0,1).toUpperCase() %></div>
    <div class="name"><%= prof.getName() + " " + prof.getSurname() %></div>
    <div class="meta">Καθηγητής</div>

    <nav class="nav">
        <a href="#register">&#9632;&nbsp; Καταχώρηση Βαθμολογίας</a>
    </nav>

    <a href="LogoutServlet" class="logout">Αποσύνδεση</a>
</aside>

<!-- Kyrio periexomeno -->
<main class="main">

<div class="topbar">
    <h1>Dashboard Καθηγητή</h1>
    <div class="sub">Καλώς ορίσατε, κ. <%= prof.getSurname() %>!</div>
</div>

<%-- Emfanisi minimaton epityxias / lathous --%>
<% if (successMsg != null) { %>
    <div class="alert alert-success"><%= successMsg %></div>
<% } %>

<% if (errorMsg != null) { %>
    <div class="alert alert-danger"><%= errorMsg %></div>
<% } %>

<!-- Kartes statistikon: mathimata kai kataxorimenoi vathmoi -->
<div class="stats">
    <div class="stat-card primary">
        <div class="label">Μαθήματά μου <span class="ic">&#9632;</span></div>
        <div class="value"><%= courseCount %></div>
    </div>
    <div class="stat-card">
        <div class="label">Καταχωρημένοι Βαθμοί <span class="ic">&#9632;</span></div>
        <div class="value"><%= gradeCount %></div>
    </div>
</div>

<!-- Forma kataxorisis neas vathmologias: POST sto ProfessorServlet (action=submitGrade) -->
<div class="card" id="register" style="max-width: 560px; margin-left: auto; margin-right: auto;">
    <h3>Καταχώρηση Νέας Βαθμολογίας</h3>
    <form action="ProfessorServlet" method="post">
        <input type="hidden" name="action" value="submitGrade">
        
        <div class="form-group">
            <label for="courseCode">Επιλογή Μαθήματος:</label>
            <select name="courseCode" id="courseCode" required>
                <option value="" disabled selected>Επιλέξτε Μάθημα...</option>
                <%
                    // Dropdown me ta mathimata tou kathigiti
                    if (coursesList != null && !coursesList.isEmpty()) {
                        for (Courses c : coursesList) {
                %>
                    <option value="<%= c.getCourseId() %>">
                        <%= c.getCourseName() %> (<%= c.getCourseId() %>)
                    </option>
                <%
                        }
                    } else {
                %>
                    <option value="" disabled>Δεν υπάρχουν διαθέσιμα μαθήματα</option>
                <%
                    }
                %>
            </select>
        </div>
        
        <div class="form-group">
            <label for="studentReg">Αριθμός Μητρώου Φοιτητή (Α.Μ.):</label>
            <input type="text" name="studentReg" id="studentReg" placeholder="π.χ. 11" required>
        </div>
        
        <div class="form-group">
            <label for="grade">Βαθμός Μαθήματος (0-10):</label>
            <input type="number" name="grade" id="grade" min="0" max="10" step="0.1"
                   placeholder="π.χ. 8.5" required>
        </div>
        
        <button type="submit" class="btn-submit">Καταχώρηση Βαθμού</button>
    </form>
</div>

<!-- Pinakas me tous idi kataxorimenous vathmous sta mathimata tou kathigiti -->
<div class="card">
<h3>Λίστα Βαθμολογιών στα Μαθήματά μου</h3>
<table>
    <thead>
        <tr>
            <th>Κωδικός Μαθήματος</th>
            <th>Τίτλος Μαθήματος</th>
            <th>Φοιτητής</th>
            <th>Βαθμός</th>
        </tr>
    </thead>
    <tbody>
        <%
            // Mia grammi gia kathe kataxorimeno vathmo
            if (existingGrades != null && !existingGrades.isEmpty()) {
                for (Grades g : existingGrades) {
        %>
                <tr>
                    <td><strong><%= g.getCourse().getCourseId() %></strong></td>
                    <td><%= g.getCourse().getCourseName() %></td>
                    <td><%= g.getStudent().getName() + " " + g.getStudent().getSurname() %></td>
                    <td><span class="grade-badge"><%= g.getGrade() %></span></td>
                </tr>
        <%
                }
            } else {
        %>
            <tr><td colspan="4" class="empty">Δεν υπάρχουν καταχωρημένες βαθμολογίες ακόμα.</td></tr>
        <%
            }
        %>
    </tbody>
</table>
</div>

<div class="footer">&copy; 2026 Πανεπιστήμιο</div>

</main>
</div>

</body>
</html>
