<%@ page import="java.sql.*, com.db.DbConnection" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ro">
<head>
    <meta charset="UTF-8">
    <title>Gestiune Servicii - SmartTel</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <style>
        /* --- TEMATICA ROZ (Consistentă cu restul aplicației) --- */
        :root {
            --bg-pink: #FCE4EC;
            --primary-pink: #C2185B;
            --accent-pink: #FF4081;
            --text-dark: #880E4F;
        }

        body {
            background-color: var(--bg-pink);
            font-family: 'Segoe UI', sans-serif;
            padding-top: 40px;
            padding-bottom: 40px;
        }

        .main-card {
            background-color: white;
            border-radius: 15px;
            box-shadow: 0 10px 25px rgba(194, 24, 91, 0.1);
            padding: 30px;
            border-top: 5px solid var(--primary-pink);
        }

        h2 {
            color: var(--primary-pink);
            font-weight: 700;
            margin-bottom: 0;
        }

        /* --- STILIZARE TABEL --- */
        .table-custom {
            border-collapse: separate;
            border-spacing: 0;
            width: 100%;
            margin-top: 10px;
        }

        .table-custom thead {
            background-color: var(--primary-pink);
            color: white;
        }

        .table-custom th {
            font-weight: 600;
            padding: 15px;
            border: none;
            text-transform: uppercase;
            font-size: 0.9rem;
        }

        .table-custom td {
            padding: 12px 15px;
            vertical-align: middle;
            border-bottom: 1px solid #f0f0f0;
            color: #555;
        }

        .table-custom tbody tr:hover {
            background-color: #FFF0F5; /* Roz pal la hover */
        }

        /* --- STILIZARE PREȚ --- */
        .price-tag {
            color: var(--primary-pink);
            font-weight: 800;
            font-size: 1.1rem;
            background-color: #FCE4EC;
            padding: 5px 10px;
            border-radius: 20px;
            display: inline-block;
        }

        /* --- BUTOANE --- */
        .btn-add {
            background-color: var(--accent-pink);
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 8px;
            font-weight: 600;
            transition: 0.3s;
        }
        .btn-add:hover {
            background-color: var(--primary-pink);
            color: white;
            transform: translateY(-2px);
        }

        .btn-back {
            background-color: #e0e0e0;
            color: #555;
            border: none;
            padding: 10px 20px;
            border-radius: 8px;
            font-weight: 600;
            transition: 0.3s;
        }
        .btn-back:hover {
            background-color: #d6d6d6;
            color: #333;
        }

        /* Butoane Actiuni */
        .action-btn {
            width: 32px;
            height: 32px;
            border-radius: 6px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            color: white;
            text-decoration: none;
            transition: 0.2s;
            margin: 0 2px;
        }
        .btn-edit { background-color: #FFB74D; }
        .btn-edit:hover { background-color: #FFA726; color: white; }
        .btn-delete { background-color: #EF5350; }
        .btn-delete:hover { background-color: #E53935; color: white; }

        .service-type-badge {
            background: #eee;
            color: #666;
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 0.85rem;
            font-weight: 600;
        }
    </style>
</head>
<body class="container">
    
    <div class="main-card">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h2><i class="fas fa-box-open me-2"></i> Catalog Servicii</h2>
                <p class="text-muted mb-0">Ofertele disponibile pentru abonați</p>
            </div>
            <div>
                <a href="index.jsp" class="btn btn-back me-2">
                    <i class="fas fa-arrow-left"></i> Înapoi
                </a>
                <a href="serviciu_form.jsp" class="btn btn-add">
                    <i class="fas fa-plus-circle"></i> Adaugă Serviciu
                </a>
            </div>
        </div>

        <div class="table-responsive">
            <table class="table table-custom">
                <thead>
                    <tr>
                        <th style="border-top-left-radius: 10px;">ID</th>
                        <th>Nume Serviciu</th>
                        <th>Descriere</th>
                        <th>Tip</th>
                        <th>Preț Lunar</th>
                        <th style="border-top-right-radius: 10px; text-align: center;">Acțiuni</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        Connection conn = DbConnection.getConnection();
                        if(conn != null) {
                            Statement stmt = conn.createStatement();
                            ResultSet rs = stmt.executeQuery("SELECT * FROM servicii");
                            
                            while(rs.next()) {
                    %>
                    <tr>
                        <td class="fw-bold text-secondary">#<%= rs.getInt("id_serviciu") %></td>
                        <td class="fw-bold" style="color: var(--text-dark);">
                            <%= rs.getString("nume_serviciu") %>
                        </td>
                        <td><%= rs.getString("descriere") %></td>
                        <td>
                            <span class="service-type-badge">
                                <i class="fas fa-tag me-1"></i><%= rs.getString("tip_serviciu") %>
                            </span>
                        </td>
                        
                        <td>
                            <span class="price-tag">
                                <%= rs.getString("pret") %> <small>RON</small>
                            </span>
                        </td>
                        
                        <td style="text-align: center;">
                            <a href="serviciu_form.jsp?id=<%= rs.getInt("id_serviciu") %>" class="action-btn btn-edit" title="Editează">
                                <i class="fas fa-pen"></i>
                            </a>
                            <a href="delete_serviciu.jsp?id=<%= rs.getInt("id_serviciu") %>" class="action-btn btn-delete" 
                               onclick="return confirm('Sigur vrei să ștergi serviciul <%= rs.getString("nume_serviciu") %>?');" title="Șterge">
                                <i class="fas fa-trash"></i>
                            </a>
                        </td>
                    </tr>
                    <% 
                            } 
                            rs.close(); stmt.close(); conn.close();
                        } else {
                    %>
                        <tr>
                            <td colspan="6" class="text-center text-danger py-4">
                                <i class="fas fa-exclamation-triangle fa-2x mb-2"></i><br>
                                Eroare la conectarea cu baza de date!
                            </td>
                        </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>

</body>
</html>