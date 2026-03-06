<%@ page import="java.sql.*, com.db.DbConnection" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String id = request.getParameter("id");
    String nume = request.getParameter("nume_serviciu");
    String descriere = request.getParameter("descriere");
    String tip = request.getParameter("tip_serviciu");
    String pret = request.getParameter("pret");
    
    String errMessage = "";

    Connection conn = DbConnection.getConnection();
    if (conn != null) {
        // --- PASUL 1: VERIFICARE DUPLICAT ---
        // Verificăm dacă mai există un ALT serviciu cu același nume
        // Logica: Caută un serviciu cu acest nume, DAR care are alt ID decât cel curent (în caz de editare)
        
        String checkSql = "SELECT count(*) FROM servicii WHERE nume_serviciu = ? AND id_serviciu != ?";
        // Dacă e adăugare (id e null), punem -1 la ID ca să nu excludem nimic
        int idVerificare = (id != null && !id.isEmpty()) ? Integer.parseInt(id) : -1;

        PreparedStatement checkStmt = conn.prepareStatement(checkSql);
        checkStmt.setString(1, nume);
        checkStmt.setInt(2, idVerificare);
        ResultSet rsCheck = checkStmt.executeQuery();
        
        if (rsCheck.next() && rsCheck.getInt(1) > 0) {
            // Am găsit un duplicat!
            errMessage = "Eroare: Există deja un serviciu cu numele '" + nume + "'!";
        }
        rsCheck.close();
        checkStmt.close();

        // --- PASUL 2: SALVAREA ---
        if (errMessage.isEmpty()) {
            PreparedStatement pst;
            if (id == null || id.isEmpty()) {
                // INSERT
                pst = conn.prepareStatement("INSERT INTO servicii(nume_serviciu, descriere, tip_serviciu, pret) VALUES(?,?,?,?)");
                pst.setString(1, nume);
                pst.setString(2, descriere);
                pst.setString(3, tip);
                pst.setString(4, pret);
            } else {
                // UPDATE
                pst = conn.prepareStatement("UPDATE servicii SET nume_serviciu=?, descriere=?, tip_serviciu=?, pret=? WHERE id_serviciu=?");
                pst.setString(1, nume);
                pst.setString(2, descriere);
                pst.setString(3, tip);
                pst.setString(4, pret);
                pst.setString(5, id);
            }
            pst.executeUpdate();
            pst.close();
            conn.close();
            
            // Succes - mergem înapoi la listă
            response.sendRedirect("servicii.jsp");
            return; 
        }
        conn.close();
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Eroare Salvare</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="container mt-5">
    <div class="alert alert-danger">
        <h4><i class="fas fa-exclamation-triangle"></i> Nu s-a putut salva!</h4>
        <p><%= errMessage %></p>
        <hr>
        <a href="javascript:history.back()" class="btn btn-danger">Înapoi la formular</a>
    </div>
</body>
</html>