<%@ page import="java.sql.*, com.db.DbConnection" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String actiune = request.getParameter("actiune");
    String id = request.getParameter("id");
    
    String id_abonat = request.getParameter("id_abonat");
    String id_serviciu = request.getParameter("id_serviciu");
    String data = request.getParameter("data_activare");
    String cost = request.getParameter("cost_lunar");

    String errorMessage = "";

    Connection conn = DbConnection.getConnection();
    
    if(conn != null) {
        PreparedStatement pst = null;
        try {
            // --- CAZUL 1: STERGERE ---
            if ("delete".equals(actiune) && id != null) {
                pst = conn.prepareStatement("DELETE FROM abonati_servicii WHERE id_abonati_servicii=?");
                pst.setString(1, id);
                pst.executeUpdate();
                response.sendRedirect("contracte.jsp");
                return;
            } 
            
            // --- CAZUL 2: VALIDARE DUPLICAT (Doar la Insert sau Update) ---
            // Verificăm dacă ACEST abonat are deja ACEST serviciu
            // Excludem ID-ul curent (în caz de update) ca să nu se blocheze singur
            String checkSql = "SELECT count(*) FROM abonati_servicii WHERE id_abonat=? AND id_serviciu=? AND id_abonati_servicii != ?";
            
            // Dacă e insert (id null), punem -1 ca să nu excludem nimic
            int currentId = (id != null && !id.isEmpty()) ? Integer.parseInt(id) : -1;

            PreparedStatement checkStmt = conn.prepareStatement(checkSql);
            checkStmt.setString(1, id_abonat);
            checkStmt.setString(2, id_serviciu);
            checkStmt.setInt(3, currentId);
            
            ResultSet rsCheck = checkStmt.executeQuery();
            if (rsCheck.next() && rsCheck.getInt(1) > 0) {
                errorMessage = "Acest abonat are deja activ acest serviciu!";
            }
            rsCheck.close();
            checkStmt.close();

            // --- CAZUL 3: SALVARE (Dacă nu e duplicat) ---
            if (errorMessage.isEmpty()) {
                if(id == null || id.isEmpty()) {
                    // INSERT
                    pst = conn.prepareStatement("INSERT INTO abonati_servicii (id_abonat, id_serviciu, data_activare, cost_lunar) VALUES (?, ?, ?, ?)");
                    pst.setString(1, id_abonat);
                    pst.setString(2, id_serviciu);
                    pst.setString(3, data);
                    pst.setString(4, cost);
                } else {
                    // UPDATE
                    pst = conn.prepareStatement("UPDATE abonati_servicii SET id_abonat=?, id_serviciu=?, data_activare=?, cost_lunar=? WHERE id_abonati_servicii=?");
                    pst.setString(1, id_abonat);
                    pst.setString(2, id_serviciu);
                    pst.setString(3, data);
                    pst.setString(4, cost);
                    pst.setString(5, id);
                }
                pst.executeUpdate();
                response.sendRedirect("contracte.jsp");
                return;
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            errorMessage = "Eroare server: " + e.getMessage();
        } finally {
            if(pst != null) pst.close();
            conn.close();
        }
    }
%>

<!DOCTYPE html>
<html lang="ro">
<head>
    <title>Eroare Contract</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="container mt-5">
    <div class="alert alert-danger shadow-sm">
        <h4 class="alert-heading"><i class="fas fa-exclamation-circle"></i> Operație refuzată!</h4>
        <p><%= errorMessage %></p>
        <hr>
        <p class="mb-0">Un abonat nu poate avea de două ori același serviciu activ.</p>
        <br>
        <button onclick="history.back()" class="btn btn-danger">Înapoi la formular</button>
    </div>
</body>
</html>