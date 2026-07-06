<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // No-cache headers: to "piso" tou browser den prepei na epanaferei ti forma me gemata pedia
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    // Lipsi tyxon minimatos lathous apo to LoginServlet
    String errorMsg = (String) request.getAttribute("errorMessage");

    // An o xristis einai idi syndedemenos, redirect sto dashboard tou rolou tou
    Object logged = session.getAttribute("loggedUser");
    if (logged != null) {
        if (logged instanceof mainpackage.Students) { response.sendRedirect("StudentServlet"); return; }
        if (logged instanceof mainpackage.Professors) { response.sendRedirect("ProfessorServlet"); return; }
        if (logged instanceof mainpackage.Secretaries) { response.sendRedirect("SecretaryServlet"); return; }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Ηλεκτρονική Γραμματεία - Αρχική</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>

<div class="app">

    <!-- Aristero panel: parousiasi tou systimatos kai ton rolon -->
    <aside class="hero-panel">
        <h2>Πανεπιστημιακό Πληροφοριακό Σύστημα</h2>
        <hr class="divider">
        <p>Η κεντρική πλατφόρμα διαχείρισης ακαδημαϊκών και διοικητικών υπηρεσιών για φοιτητές, καθηγητές και γραμματεία.</p>

        <div class="role">
            <b>Φοιτητής</b>
            Προβολή βαθμολογίας ανά μάθημα, ανά εξάμηνο και συνολικής βαθμολογίας.
        </div>
        <div class="role">
            <b>Καθηγητής</b>
            Προβολή λίστας βαθμολογίας ανά μάθημα και καταχώρηση βαθμολογίας.
        </div>
        <div class="role">
            <b>Γραμματεία</b>
            Προβολή μαθημάτων (τίτλος, εξάμηνο, υπεύθυνος καθηγητής) και ανάθεση μαθήματος σε καθηγητή.
        </div>
    </aside>

    <!-- Deksi tmima: forma syndesis pou kanei POST sto LoginServlet -->
    <main class="main login-main">
        <div class="login-card">
            <h3>Σύνδεση</h3>
            <div class="hint">Εισάγετε τα στοιχεία σας για να συνδεθείτε.</div>

            <%-- Emfanisi minimatos lathous an yparxei --%>
            <% if (errorMsg != null) { %>
                <div class="alert alert-danger"><%= errorMsg %></div>
            <% } %>

            <form action="LoginServlet" method="POST">
                <div class="form-group">
                    <label for="username">Όνομα Χρήστη (Username):</label>
                    <input type="text" id="username" name="username" placeholder="π.χ. nikos_prof" required autocomplete="username">
                </div>
                <div class="form-group">
                    <label for="password">Κωδικός Πρόσβασης (Password):</label>
                    <input type="password" id="password" name="password" placeholder="••••••••" required autocomplete="current-password">
                </div>
                <button type="submit" class="btn-submit">Σύνδεση</button>
            </form>
        </div>
        <div class="footer">&copy; 2026 Πανεπιστήμιο</div>
    </main>

</div>

</body>
</html>
