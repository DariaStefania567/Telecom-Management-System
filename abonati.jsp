<%@ page import="java.sql.*, com.db.DbConnection" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ro">
<head>
    <meta charset="UTF-8">
    <title>Lista Abonați - SmartTel</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <style>
        /* --- TEMATICA ROZ (Importată din index) --- */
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
            margin-bottom: 25px;
        }

        /* --- STILIZARE TABEL --- */
        .table-custom {
            border-collapse: separate;
            border-spacing: 0;
            width: 100%;
        }

        .table-custom thead {
            background-color: var(--primary-pink);
            color: white;
        }

        .table-custom th {
            font-weight: 600;
            padding: 15px;
            border: none;
        }

        .table-custom td {
            padding: 12px 15px;
            vertical-align: middle;
            border-bottom: 1px solid #f0f0f0;
            color: #555;
        }

        .table-custom tbody tr:hover {
            background-color: #FFF0F5; /* Roz foarte pal la hover */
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

        /* Butoane Actiuni (Mici) */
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

        .btn-edit { background-color: #FFB74D; } /* Portocaliu */
        .btn-edit:hover { background-color: #FFA726; color: white; }

        .btn-delete { background-color: #EF5350; } /* Rosu */
        .btn-delete:hover { background-color: #E53935; color: white; }

        .pass-text {
            font-family: 'Courier New', monospace;
            color: #D32F2F;
            font-weight: bold;
            background: #FFEBEE;
            padding: 2px 6px;
            border-radius: 4px;
            font-size: 0.9rem;
        }
    </style>
</head>
<body class="container">
    
    <div class="main-card">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h2><i class="fas fa-users me-2"></i> Registru Abonați</h2>
                <p class="text-muted mb-0">Gestionează baza de date a clienților</p>
            </div>
            <div>
                <a href="index.jsp" class="btn btn-back me-2">
                    <i class="fas fa-arrow-left"></i> Înapoi
                </a>
                <a href="abonat_form.jsp" class="btn btn-add">
                    <i class="fas fa-user-plus"></i> Adaugă Abonat
                </a>
            </div>
        </div>

        <div class="table-responsive">
            <table class="table table-custom">
                <thead>
                    <tr>
                        <th style="border-top-left-radius: 10px;">ID</th>
                        <th>Nume</th>
                        <th>Prenume</th>
                        <th>Email</th>
                        <th>Telefon</th>
                        <th>CNP</th>
                        <th>Parola</th>
                        <th style="border-top-right-radius: 10px; text-align: center;">Acțiuni</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        Connection conn = DbConnection.getConnection();
                        // Verificam conexiunea sa nu fie null (pentru siguranta)
                        if (conn != null) {
                            Statement stmt = conn.createStatement();
                            ResultSet rs = stmt.executeQuery("SELECT * FROM abonati");
                            
                            while(rs.next()) {
                    %>
                    <tr>
                        <td class="fw-bold text-secondary">#<%= rs.getInt("id_abonat") %></td>
                        <td><%= rs.getString("nume") %></td>
                        <td><%= rs.getString("prenume") %></td>
                        <td><%= rs.getString("email") %></td>
                        <td>
                            <i class="fas fa-phone-alt text-muted me-1" style="font-size:0.8em;"></i>
                            <%= rs.getString("telefon") %>
                        </td>
                        <td><%= rs.getString("cnp") %></td>
                        
                        <td><span class="pass-text"><%= rs.getString("parola") %></span></td>
                        
                        <td style="text-align: center;">
                            <a href="abonat_form.jsp?id=<%= rs.getInt("id_abonat") %>" class="action-btn btn-edit" title="Editează">
                                <i class="fas fa-pen"></i>
                            </a>
                            <a href="delete_abonat.jsp?id=<%= rs.getInt("id_abonat") %>" class="action-btn btn-delete" 
                               onclick="return confirm('Ești sigur că vrei să ștergi abonatul <%= rs.getString("nume") %>?');" title="Șterge">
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
                            <td colspan="8" class="text-center text-danger py-4">
                                <i class="fas fa-exclamation-triangle fa-2x mb-2"></i><br>
                                Nu s-a putut stabili conexiunea la baza de date!
                            </td>
                        </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>

</body>
</html>