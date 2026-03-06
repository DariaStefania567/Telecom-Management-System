<%@ page import="java.sql.*, com.db.DbConnection" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ro">
<head>
    <meta charset="UTF-8">
    <title>Contracte Active - SmartTel</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root { --bg-pink: #FCE4EC; --primary-pink: #C2185B; --accent-pink: #FF4081; --text-dark: #880E4F; }
        body { background-color: var(--bg-pink); font-family: 'Segoe UI', sans-serif; padding: 40px 0; }
        .main-card { background: white; border-radius: 15px; box-shadow: 0 10px 25px rgba(194, 24, 91, 0.1); padding: 30px; border-top: 5px solid var(--primary-pink); }
        h2 { color: var(--primary-pink); font-weight: 700; }
        .table-custom thead { background-color: var(--primary-pink); color: white; }
        .table-custom th, .table-custom td { padding: 15px; vertical-align: middle; }
        .btn-add { background-color: var(--accent-pink); color: white; border: none; padding: 8px 15px; border-radius: 5px; text-decoration: none; font-weight: 600; }
        .btn-add:hover { background-color: var(--primary-pink); color: white; }
        .action-btn { width: 32px; height: 32px; border-radius: 6px; display: inline-flex; align-items: center; justify-content: center; color: white; margin: 0 2px; text-decoration: none; }
        .btn-edit { background-color: #FFB74D; }
        .btn-delete { background-color: #EF5350; }
    </style>
</head>
<body class="container">
    <div class="main-card">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h2><i class="fas fa-file-signature me-2"></i> Contracte Active</h2>
                <p class="text-muted mb-0">Gestionează serviciile active ale abonaților</p>
            </div>
            <div>
                <a href="index.jsp" class="btn btn-secondary me-2">
                    <i class="fas fa-arrow-left"></i> Înapoi
                </a>
                <a href="contract_form.jsp" class="btn btn-add">
                    <i class="fas fa-plus"></i> Contract Nou
                </a>
            </div>
        </div>

        <div class="table-responsive">
            <table class="table table-custom">
                <thead>
                    <tr>
                        <th style="border-top-left-radius: 10px;">Abonat</th>
                        <th>Serviciu</th>
                        <th>Data Activare</th>
                        <th>Cost Lunar</th>
                        <th style="border-top-right-radius: 10px; text-align:center;">Acțiuni</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        Connection conn = DbConnection.getConnection();
                        if(conn != null) {
                            // CORECTIE: Folosim asv.id_abonati_servicii
                            String sql = "SELECT asv.id_abonati_servicii, a.nume, a.prenume, s.nume_serviciu, asv.data_activare, asv.cost_lunar " +
                                         "FROM abonati_servicii asv " +
                                         "JOIN abonati a ON asv.id_abonat = a.id_abonat " +
                                         "JOIN servicii s ON asv.id_serviciu = s.id_serviciu " +
                                         "ORDER BY asv.data_activare DESC";
                            
                            Statement stmt = conn.createStatement();
                            ResultSet rs = stmt.executeQuery(sql);
                            while(rs.next()) {
                    %>
                    <tr>
                        <td class="fw-bold text-secondary">
                            <%= rs.getString("nume") %> <%= rs.getString("prenume") %>
                        </td>
                        <td>
                            <span class="badge bg-info text-dark"><%= rs.getString("nume_serviciu") %></span>
                        </td>
                        <td><%= rs.getDate("data_activare") %></td>
                        <td class="text-success fw-bold"><%= rs.getString("cost_lunar") %> Lei</td>
                        
                        <td style="text-align: center;">
    <a href="contract_form.jsp?id=<%= rs.getInt("id_abonati_servicii") %>" class="action-btn btn-edit" title="Editează">
        <i class="fas fa-pen"></i>
    </a>
    
    <a href="save_contract.jsp?actiune=delete&id=<%= rs.getInt("id_abonati_servicii") %>" 
       class="action-btn btn-delete" 
       onclick="return confirm('Sigur vrei să ștergi acest contract?');" 
       title="Șterge">
        <i class="fas fa-trash"></i>
    </a>
</td>
                    </tr>
                    <% 
                            }
                            rs.close(); stmt.close(); conn.close();
                        }
                    %>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>