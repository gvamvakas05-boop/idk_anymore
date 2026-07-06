<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.LinkedHashMap" %>
<%@ page import="mainpackage.Students" %>
<%@ page import="mainpackage.Grades" %>

<%
    // Elegxos asfaleias: an den yparxei syndedemenos foititis -> index
    Students student = (Students) session.getAttribute("loggedUser");
    if (student == null) {
        response.sendRedirect("index.jsp");
        return;
    }

    // Lipsi tis listas vathmon pou esteile to StudentServlet
    List<Grades> grades = (List<Grades>) request.getAttribute("studentGrades");

    // Omadopoiisi ana examino kai ypologismos genikou mesou orou
    Map<Integer, java.util.List<Grades>> bySemester = new LinkedHashMap<>();
    double sum = 0.0;
    int count = 0;
    if (grades != null) {
        for (Grades g : grades) {
            int sem = g.getCourse().getSemester();
            bySemester.computeIfAbsent(sem, k -> new java.util.ArrayList<>()).add(g);
            sum += g.getGrade();
            count++;
        }
    }
    double overallAvg = (count > 0) ? (sum / count) : 0.0;
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Portal Φοιτητή</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>

<div class="app">

<!-- Sidebar me ta stoixeia tou foititi -->
<aside class="sidebar">
    <div class="avatar"><%= student.getName().substring(0,1).toUpperCase() %></div>
    <div class="name"><%= student.getName() + " " + student.getSurname() %></div>
    <div class="meta">Φοιτητής &middot; <%= student.getDepartment() %></div>
    <div class="meta">Α.Μ.: <%= student.getId() %></div>

    <a href="LogoutServlet" class="logout">Αποσύνδεση</a>
</aside>

<!-- Kyrio periexomeno -->
<main class="main">

<div class="topbar">
    <h1>Dashboard Φοιτητή</h1>
    <div class="sub">Καλώς όρισες, <%= student.getName() %>!</div>
</div>

<!-- Kartes statistikon: mesos oros, plithos mathimaton, examina -->
<div class="stats">
    <div class="stat-card primary">
        <div class="label">Γενικός Μέσος Όρος <span class="ic">&#9733;</span></div>
        <div class="value"><%= count > 0 ? String.format("%.2f", overallAvg) : "—" %></div>
    </div>
    <div class="stat-card">
        <div class="label">Εξετασμένα Μαθήματα <span class="ic">&#9632;</span></div>
        <div class="value"><%= count %></div>
    </div>
    <div class="stat-card">
        <div class="label">Εξάμηνα με Βαθμούς <span class="ic">&#9632;</span></div>
        <div class="value"><%= bySemester.size() %></div>
    </div>
</div>

<!-- 1. Vathmologia ana mathima -->
<div class="card">
<h3>Βαθμολογία ανά Μάθημα</h3>
<table>
    <thead>
        <tr>
            <th>Κωδικός Μαθήματος</th>
            <th>Τίτλος Μαθήματος</th>
            <th>Εξάμηνο</th>
            <th>Βαθμός</th>
        </tr>
    </thead>
    <tbody>
        <%
            // Mia grammi pinaka gia kathe vathmo
            if (grades != null && !grades.isEmpty()) {
                for (Grades g : grades) {
        %>
                <tr>
                    <td><strong><%= g.getCourse().getCourseId() %></strong></td>
                    <td><%= g.getCourse().getCourseName() %></td>
                    <td><%= g.getCourse().getSemester() %>ο</td>
                    <td><span class="grade-badge"><%= g.getGrade() %></span></td>
                </tr>
        <%
                }
            } else {
        %>
            <tr><td colspan="4" class="empty">Δεν έχουν καταχωρηθεί βαθμοί για τα μαθήματά σου ακόμα.</td></tr>
        <%
            }
        %>
    </tbody>
</table>
</div>

<!-- 2. Vathmologia ana examino, me meso oro ana examino -->
<div class="card">
<h3>Βαθμολογία ανά Εξάμηνο</h3>
<%
    if (bySemester.isEmpty()) {
%>
    <p class="empty">Δεν υπάρχουν βαθμοί προς εμφάνιση.</p>
<%
    } else {
        // Gia kathe examino: ypologismos mesou orou kai pinakas mathimaton
        for (Map.Entry<Integer, java.util.List<Grades>> entry : bySemester.entrySet()) {
            java.util.List<Grades> semGrades = entry.getValue();
            double semSum = 0.0;
            for (Grades g : semGrades) semSum += g.getGrade();
            double semAvg = semGrades.isEmpty() ? 0.0 : semSum / semGrades.size();
%>
    <div class="sem-title">
        <span><%= entry.getKey() %>ο Εξάμηνο</span>
        <span class="avg">Μ.Ο. <%= String.format("%.2f", semAvg) %></span>
    </div>
    <table>
        <thead>
            <tr><th>Κωδικός</th><th>Τίτλος Μαθήματος</th><th>Βαθμός</th></tr>
        </thead>
        <tbody>
        <%
            for (Grades g : semGrades) {
        %>
            <tr>
                <td><strong><%= g.getCourse().getCourseId() %></strong></td>
                <td><%= g.getCourse().getCourseName() %></td>
                <td><span class="grade-badge"><%= g.getGrade() %></span></td>
            </tr>
        <%
            }
        %>
        </tbody>
    </table>
<%
        }
    }
%>
</div>

<!-- 3. Synoliki vathmologia -->
<div class="summary-card">
    Σύνολο εξετασμένων μαθημάτων: <%= count %>
    &nbsp;&middot;&nbsp;
    Γενικός Μέσος Όρος: <span class="big"><%= count > 0 ? String.format("%.2f", overallAvg) : "—" %></span>
</div>

<div class="footer">&copy; 2026 Πανεπιστήμιο</div>

</main>
</div>

</body>
</html>
