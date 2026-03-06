<%@ page import="java.sql.*, com.db.DbConnection" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Variabile pentru statistici
    int totalAbonati = 0;
    int totalServicii = 0;
    int totalContracte = 0;

    Connection conn = DbConnection.getConnection(); //conectarea la bd
    if(conn != null) {
        try {
            Statement stmt = conn.createStatement();
            //3 interogari SQL-statistici in timp real
            // 1. Numara Abonati
            ResultSet rs1 = stmt.executeQuery("SELECT count(*) FROM abonati");
            if(rs1.next()) totalAbonati = rs1.getInt(1);//salveaza in variabila totalAbonati
            rs1.close();

            // 2. Numara Servicii
            ResultSet rs2 = stmt.executeQuery("SELECT count(*) FROM servicii");
            if(rs2.next()) totalServicii = rs2.getInt(1);
            rs2.close();

            // 3. Numara Contracte Active
            ResultSet rs3 = stmt.executeQuery("SELECT count(*) FROM abonati_servicii");
            if(rs3.next()) totalContracte = rs3.getInt(1);
            rs3.close();

            stmt.close();
            conn.close();
        } catch(Exception e) {
            e.printStackTrace();
        }
    }
%>

<!DOCTYPE html>
<html lang="ro">
<head>
    <meta charset="UTF-8">
    <title>Dashboard - SmartTel</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        :root {
            --bg-pink: #FCE4EC;
            --primary-pink: #C2185B;
            --accent-pink: #FF4081;
            --text-dark: #880E4F;
        }

        body {
            background-color: var(--bg-pink);
            font-family: 'Segoe UI', sans-serif;
            padding-top: 50px;
        }

        .hero-section {
            text-align: center;
            margin-bottom: 50px;
            color: var(--text-dark);
        }

        .hero-section h1 {
            font-weight: 800;
            font-size: 2.5rem;
        }

        /* --- STILIZARE CARDURI DASHBOARD --- */
        .dashboard-card {
            background: white;
            border: none;
            border-radius: 15px;
            padding: 30px;
            box-shadow: 0 10px 20px rgba(194, 24, 91, 0.1);
            transition: all 0.3s ease;
            text-align: center;
            text-decoration: none; /* Scoate sublinierea link-ului */
            display: block; /* Face tot cardul clickabil */
            height: 100%;
            border-bottom: 5px solid transparent;
        }

        .dashboard-card:hover {
            transform: translateY(-10px);
            box-shadow: 0 15px 30px rgba(194, 24, 91, 0.2);
        }

        /* Culori specifice pentru fiecare card */
        .card-abonati { border-bottom-color: #42A5F5; }
        .card-servicii { border-bottom-color: #FFA726; }
        .card-contracte { border-bottom-color: #EF5350; }

        .card-icon {
            font-size: 3rem;
            margin-bottom: 20px;
        }
        
        .card-count {
            font-size: 2.5rem;
            font-weight: 800;
            color: var(--text-dark);
            margin: 10px 0;
        }

        .card-title {
            color: #666;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        .footer {
            text-align: center;
            margin-top: 50px;
            color: var(--primary-pink);
            font-size: 0.9rem;
        }
    </style>
</head>
<body class="container">

    <div class="hero-section">
        <h1><i class="fas fa-mobile-alt me-3"></i>SmartTel Admin</h1>
        <p class="lead">Panou de administrare pentru servicii de telecomunicații</p>
    </div>

    <div class="row g-4">
        
        <div class="col-md-4">
            <a href="abonati.jsp" class="dashboard-card card-abonati">
                <div class="card-icon text-primary">
                    <i class="fas fa-users"></i>
                </div>
                <div class="card-count"><%= totalAbonati %></div>
                <div class="card-title">Abonați Înregistrați</div>
            </a>
        </div>

        <div class="col-md-4">
            <a href="servicii.jsp" class="dashboard-card card-servicii">
                <div class="card-icon text-warning">
                    <i class="fas fa-list-ul"></i>
                </div>
                <div class="card-count"><%= totalServicii %></div>
                <div class="card-title">Tipuri de Servicii</div>
            </a>
        </div>

        <div class="col-md-4">
            <a href="contracte.jsp" class="dashboard-card card-contracte">
                <div class="card-icon text-danger">
                    <i class="fas fa-file-signature"></i>
                </div>
                <div class="card-count"><%= totalContracte %></div>
                <div class="card-title">Contracte Active</div>
            </a>
        </div>
    </div>

    <div class="footer">
        &copy; 2026 SmartTel Systems. Toate drepturile rezervate.
    </div>

</body>
</html>