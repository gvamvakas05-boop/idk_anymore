<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="mainpackage.Courses" %>
<%@ page import="mainpackage.Professors" %>
<%@ page import="mainpackage.Secretaries" %>

<%
    // Elegxos asfaleias: an den yparxei syndedemeni grammateia -> index
    Secretaries sec = (Secretaries) session.getAttribute("loggedUser");
    if (sec == null) {
        response.sendRedirect("index.jsp");
        return;
    }

    // Lipsi ton liston pou esteile to SecretaryServlet meso tou request
    List<Courses> coursesList = (List<Courses>) request.getAttribute("coursesList");
    List<Professors> professorsList = (List<Professors>) request.getAttribute("professorsList");

    // Flash messages: emfanizontai mia fora kai diagrafontai apo to session
    String successMsg = (String) session.getAttribute("successMessage");
    String errorMsg = (String) session.getAttribute("errorMessage");

    if (successMsg != null) session.removeAttribute("successMessage");
    if (errorMsg != null) session.removeAttribute("errorMessage");

    // Statistika gia tis kartes tou dashboard
    int courseCount = (coursesList != null) ? coursesList.size() : 0;
    int professorCount = (professorsList != null) ? professorsList.size() : 0;
    int unassignedCount = 0;
    if (coursesList != null) {
        for (Courses c : coursesList) {
            if (c.getProfessor() == null) unassignedCount++;
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Dashboard Γραμματείας</title>
    <link rel="stylesheet" href="style.css">
    <style>
        /* Eidiki rythmisi selidas: to dropdown anathesis mesa ston pinaka */
        table select { min-width: 230px; max-width: 300px; font-size: 16px; padding-top: 11px; padding-bottom: 11px; }
        table form { flex-wrap: wrap; }
    </style>
</head>
<body>

<div class="app">

<!-- Sidebar me ta stoixeia tis grammateias -->
<aside class="sidebar">
    <div class="avatar"><%= sec.getName().substring(0,1).toUpperCase() %></div>
    <div class="name"><%= sec.getName() + " " + sec.getSurname() %></div>
    <div class="meta">Γραμματεία</div>

    <nav class="nav">
        <a href="#courses">&#9632;&nbsp; Πρόγραμμα Σπουδών</a>
    </nav>

    <a href="LogoutServlet" class="logout">Αποσύνδεση</a>
</aside>

<!-- Kyrio periexomeno -->
<main class="main">

<div class="topbar">
    <h1>Dashboard Γραμματείας</h1>
    <div class="sub">Καλώς ορίσατε, <%= sec.getName() %>!</div>
</div>

<%-- Emfanisi minimaton epityxias / lathous --%>
<% if (successMsg != null) { %>
    <div class="alert alert-success"><%= successMsg %></div>
<% } %>

<% if (errorMsg != null) { %>
    <div class="alert alert-danger"><%= errorMsg %></div>
<% } %>

<!-- Kartes statistikon: mathimata, kathigites, mathimata xoris anathesi -->
<div class="stats">
    <div class="stat-card primary">
        <div class="label">Μαθήματα <span class="ic">&#9632;</span></div>
        <div class="value"><%= courseCount %></div>
    </div>
    <div class="stat-card">
        <div class="label">Καθηγητές <span class="ic">&#9632;</span></div>
        <div class="value"><%= professorCount %></div>
    </div>
    <div class="stat-card">
        <div class="label">Χωρίς Ανάθεση <span class="ic">&#9733;</span></div>
        <div class="value"><%= unassignedCount %></div>
    </div>
</div>

<!-- Pinakas programmatos spoudon me forma anathesis kathigiti ana mathima -->
<div class="card" id="courses" style="max-width: 1150px; margin-left: auto; margin-right: auto;">
<div class="card-head">
    <h3>Πρόγραμμα Σπουδών &amp; Αναθέσεις Καθηγητών</h3>
</div>
<table>
    <thead>
        <tr>
            <th>Κωδικός Μαθήματος</th>
            <th>Τίτλος Μαθήματος</th>
            <th>Εξάμηνο</th>
            <th>Υπεύθυνος Καθηγητής</th>
            <th>Ενέργεια Ανάθεσης Καθηγητή</th>
        </tr>
    </thead>
    <tbody>
        <%
            // Mia grammi gia kathe mathima
            if (coursesList != null && !coursesList.isEmpty()) {
                for (Courses c : coursesList) {
        %>
                <tr>
                    <td><strong><%= c.getCourseId() %></strong></td>
                    <td><%= c.getCourseName() %></td>
                    <td><%= c.getSemester() %>ο</td>
                    <td>
                        <%-- Emfanisi tou kathigiti pou exei analavei to mathima (an yparxei) --%>
                        <% if (c.getProfessor() != null) { %>
                            <span class="prof-badge"><%= c.getProfessor().getName() + " " + c.getProfessor().getSurname() %></span>
                        <% } else { %>
                            <span style="color: gray; font-style: italic;">Δεν έχει ανατεθεί</span>
                        <% } %>
                    </td>
                    <td>
                        <%-- Forma anathesis: POST sto SecretaryServlet (action=assign) --%>
                        <form action="SecretaryServlet" method="POST" style="margin:0; display: flex; gap: 10px; align-items: center;">
                            <input type="hidden" name="action" value="assign">
                            <input type="hidden" name="courseCode" value="<%= c.getCourseId() %>">
         
                            <select name="professorId" required>
                                <option value="" disabled selected>Αλλαγή Καθηγητή...</option>
                                <%
                                    // Dropdown me olous tous kathigites
                                    if (professorsList != null && !professorsList.isEmpty()) {
                                        for (Professors p : professorsList) {
                                %>
                                        <option value="<%= p.getId() %>">
                                            <%= p.getName() + " " + p.getSurname() %>
                                        </option>
                                <%
                                        }
                                    } else {
                                %>
                                        <option value="" disabled>Δεν βρέθηκαν καθηγητές</option>
                                <%
                                    }
                                %>
                            </select>
      
                            <button type="submit" class="btn-accent">Ανάθεση</button>
                        </form>
                    </td>
                </tr>
        <% 
                }
            } else {
        %>
            <tr>
                <td colspan="5" class="empty">
                    Δεν στάλθηκαν διαθέσιμα μαθήματα από το Servlet!
                </td>
            </tr>
        <% } %>
    </tbody>
</table>
</div>

<div class="footer">&copy; 2026 Πανεπιστήμιο</div>

</main>
</div>

</body>
</html>
