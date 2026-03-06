<%@ page import="java.sql.*, com.db.DbConnection" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String id = request.getParameter("id");
    String nume = "", prenume = "", email = "", telefon = "", cnp = "", parola = "";
    
    // Logica de preluare date pentru editare
    if(id != null) {
        Connection conn = DbConnection.getConnection();
        if(conn != null) {
            PreparedStatement pst = conn.prepareStatement("SELECT * FROM abonati WHERE id_abonat=?");
            pst.setString(1, id);
            ResultSet rs = pst.executeQuery();
            if(rs.next()) {
                nume = rs.getString("nume");
                prenume = rs.getString("prenume");
                email = rs.getString("email");
                telefon = rs.getString("telefon");
                cnp = rs.getString("cnp");
                parola = rs.getString("parola");
            }
            conn.close();
        }
    }
%>
<!DOCTYPE html>
<html lang="ro">
<head>
    <title><%= (id == null) ? "Adaugă" : "Editează" %> Abonat</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <script>
        // Funcție care permite doar litere (pentru Nume/Prenume)
        function valideazaLitere(input) {
            input.value = input.value.replace(/[^a-zA-ZăâîșțĂÂÎȘȚ\s-]/g, '');
        }

        // Funcție care permite doar cifre (pentru Telefon/CNP)
        function valideazaCifre(input) {
            input.value = input.value.replace(/\D/g, '');
        }
    </script>
</head>
<body class="container mt-4">
    <div class="card p-4 mx-auto" style="max-width: 600px; box-shadow: 0 4px 8px rgba(0,0,0,0.1);">
        <h3 class="text-center mb-4"><%= (id == null) ? "Adaugă Abonat Nou" : "Editează Abonat" %></h3>
        
        <form action="save_abonat.jsp" method="post">
            <% if(id != null) { %> <input type="hidden" name="id" value="<%= id %>"> <% } %>
            
            <div class="mb-3">
                <label class="form-label">Nume</label>
                <input type="text" name="nume" class="form-control" value="<%= nume %>" required
                       oninput="valideazaLitere(this)"
                       placeholder="Ex: Popescu">
                <div class="form-text">Sunt permise doar litere.</div>
            </div>

            <div class="mb-3">
                <label class="form-label">Prenume</label>
                <input type="text" name="prenume" class="form-control" value="<%= prenume %>" required
                       oninput="valideazaLitere(this)"
                       placeholder="Ex: Andrei">
            </div>

            <div class="mb-3">
                <label class="form-label">Email</label>
                <input type="email" name="email" class="form-control" value="<%= email %>" required
                       pattern="[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}$"
                       title="Introduceți un email valid (ex: nume@domeniu.com)">
                <div class="form-text">Trebuie să conțină '@' și un punct '.'</div>
            </div>

            <div class="mb-3">
                <label class="form-label">Telefon</label>
                <input type="text" name="telefon" class="form-control" value="<%= telefon %>" required
                       maxlength="10"
                       pattern="\d{10}"
                       oninput="valideazaCifre(this)"
                       title="Numărul trebuie să conțină exact 10 cifre"
                       placeholder="07xxxxxxxx">
                <div class="form-text">Maxim 10 cifre, fără litere.</div>
            </div>

            <div class="mb-3">
                <label class="form-label">CNP</label>
                <input type="text" name="cnp" class="form-control" value="<%= cnp %>" required
                       maxlength="13"
                       pattern="\d{13}"
                       oninput="valideazaCifre(this)"
                       title="CNP-ul trebuie să aibă exact 13 cifre"
                       placeholder="Cod numeric personal (13 cifre)">
            </div>

            <div class="mb-3">
                <label class="form-label text-danger">Parola (Se vede în clar)</label>
                <input type="text" name="parola" class="form-control border-danger" value="<%= parola %>" required>
            </div>
            
           <div class="d-flex justify-content-between mt-4">
                <a href="abonati.jsp" class="btn btn-secondary">
                    <i class="fas fa-arrow-left"></i> Anulează
                </a>
                
                <button type="submit" class="btn btn-success">
                    <i class="fas fa-save"></i> Salvează
                </button>
            </div>
        </form>
    </div>
</body>
</html>