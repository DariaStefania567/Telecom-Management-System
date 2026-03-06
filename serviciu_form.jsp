<%@ page import="java.sql.*, com.db.DbConnection" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Verificam daca suntem pe modul EDITARE (avem ID in URL)
    String id = request.getParameter("id");
    
    // Variabile pentru a tine minte datele (initial goale)
    String nume = "", descriere = "", tip = "", pret = "";
    
    // Logica de incarcare date din baza de date
    if(id != null) {
        Connection conn = DbConnection.getConnection();
        if(conn != null) {
            PreparedStatement pst = conn.prepareStatement("SELECT * FROM servicii WHERE id_serviciu=?");
            pst.setString(1, id);
            ResultSet rs = pst.executeQuery();
            if(rs.next()) {
                nume = rs.getString("nume_serviciu");
                descriere = rs.getString("descriere");
                tip = rs.getString("tip_serviciu");
                pret = rs.getString("pret");
            }
            conn.close();
        }
    }
%>
<!DOCTYPE html>
<html lang="ro">
<head>
    <title><%= (id == null) ? "Adaugă" : "Editează" %> Serviciu</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    
    <script>
        // Funcție care previne introducerea numerelor negative
        function valideazaPret(input) {
            // 1. Dacă valoarea este mai mică decât 0, o resetăm sau o facem pozitivă
            if (input.value < 0) {
                input.value = Math.abs(input.value); 
            }
            // 2. Extra siguranță: înlocuiește orice caracter '-' cu nimic
            // (util dacă browserul permite tastarea minusului înainte de a valida numărul)
            if (input.value.includes('-')) {
                input.value = input.value.replace('-', '');
            }
        }
    </script>
</head>
<body class="container mt-4">
    <div class="card p-4 mx-auto" style="max-width: 600px;">
        <h3><%= (id == null) ? "Adaugă Serviciu Nou" : "Editează Serviciu Existent" %></h3>
        <hr>
        
        <form action="save_serviciu.jsp" method="post">
            <% if(id != null) { %> 
                <input type="hidden" name="id" value="<%= id %>"> 
            <% } %>
            
            <div class="mb-3">
                <label>Nume Serviciu</label>
                <input type="text" name="nume_serviciu" class="form-control" value="<%= nume %>" required>
            </div>
            
            <div class="mb-3">
                <label>Descriere</label>
                <textarea name="descriere" class="form-control" rows="3"><%= descriere %></textarea>
            </div>
            
            <div class="mb-3">
                <label>Tip Serviciu (ex: Voce, Internet, TV)</label>
                <input type="text" name="tip_serviciu" class="form-control" value="<%= tip %>" required>
            </div>
            
            <div class="mb-3">
                <label>Preț Lunar (Lei)</label>
                <input type="number" 
                       step="0.01" 
                       min="0" 
                       name="pret" 
                       class="form-control" 
                       value="<%= pret %>" 
                       oninput="valideazaPret(this)"
                       placeholder="0.00"
                       required>
                <small class="text-muted">Prețul trebuie să fie pozitiv.</small>
            </div>
            
            <div class="d-grid gap-2">
                <button type="submit" class="btn btn-success">Salvează Modificările</button>
                <a href="servicii.jsp" class="btn btn-secondary">Anulează</a>
            </div>
        </form>
    </div>
</body>
</html>