<%@ page import="java.sql.*, com.db.DbConnection" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String id = request.getParameter("id");
    String id_abonat = "", id_serviciu = "", data_activare = "", cost_lunar = "";
    boolean isEdit = (id != null);

    Connection conn = DbConnection.getConnection();
    
    // Daca e editare, incarcam datele contractului existent
    if(isEdit && conn != null) {
        // CORECTIE: WHERE id_abonati_servicii = ?
        PreparedStatement pst = conn.prepareStatement("SELECT * FROM abonati_servicii WHERE id_abonati_servicii=?");
        pst.setString(1, id);
        ResultSet rs = pst.executeQuery();
        if(rs.next()) {
            id_abonat = rs.getString("id_abonat");
            id_serviciu = rs.getString("id_serviciu");
            data_activare = rs.getString("data_activare");
            cost_lunar = rs.getString("cost_lunar");
        }
        rs.close();
        pst.close();
    }
%>
<!DOCTYPE html>
<html lang="ro">
<head>
    <title><%= isEdit ? "Editează" : "Adaugă" %> Contract</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <script>
        function valideazaPret(input) {
            if (input.value < 0) input.value = Math.abs(input.value);
            if (input.value.includes('-')) input.value = input.value.replace('-', '');
        }
    </script>
</head>
<body class="container mt-4">
    <div class="card p-4 mx-auto" style="max-width: 600px; border-top: 5px solid #C2185B;">
        <h3 class="mb-4" style="color: #C2185B;"><%= isEdit ? "Editează Contract" : "Contract Nou" %></h3>
        
        <form action="save_contract.jsp" method="post">
            <% if(isEdit) { %> <input type="hidden" name="id" value="<%= id %>"> <% } %>
            
            <div class="mb-3">
                <label class="form-label">Abonat</label>
                <select name="id_abonat" class="form-select" required>
                    <option value="">-- Alege Abonat --</option>
                    <%
                        if(conn != null) {
                            Statement stAbonati = conn.createStatement();
                            ResultSet rsAbonati = stAbonati.executeQuery("SELECT id_abonat, nume, prenume FROM abonati ORDER BY nume");
                            while(rsAbonati.next()) {
                                String selected = rsAbonati.getString("id_abonat").equals(id_abonat) ? "selected" : "";
                    %>
                        <option value="<%= rsAbonati.getInt("id_abonat") %>" <%= selected %>>
                            <%= rsAbonati.getString("nume") %> <%= rsAbonati.getString("prenume") %> (ID: <%= rsAbonati.getInt("id_abonat") %>)
                        </option>
                    <% 
                            }
                            rsAbonati.close(); stAbonati.close();
                        }
                    %>
                </select>
            </div>

            <div class="mb-3">
                <label class="form-label">Serviciu</label>
                <select name="id_serviciu" class="form-select" required>
                    <option value="">-- Alege Serviciu --</option>
                    <%
                        if(conn != null) {
                            Statement stServ = conn.createStatement();
                            ResultSet rsServ = stServ.executeQuery("SELECT id_serviciu, nume_serviciu, pret FROM servicii ORDER BY nume_serviciu");
                            while(rsServ.next()) {
                                String selected = rsServ.getString("id_serviciu").equals(id_serviciu) ? "selected" : "";
                    %>
                        <option value="<%= rsServ.getInt("id_serviciu") %>" <%= selected %>>
                            <%= rsServ.getString("nume_serviciu") %> (Standard: <%= rsServ.getString("pret") %> Lei)
                        </option>
                    <% 
                            }
                            rsServ.close(); stServ.close();
                        }
                    %>
                </select>
            </div>

            <div class="mb-3">
                <label class="form-label">Data Activare</label>
                <input type="date" name="data_activare" class="form-control" value="<%= data_activare %>" required>
            </div>

            <div class="mb-3">
                <label class="form-label">Cost Negociat (Lei)</label>
                <input type="number" step="0.01" min="0" name="cost_lunar" class="form-control" 
                       value="<%= cost_lunar %>" oninput="valideazaPret(this)" required>
            </div>
            
            <div class="d-flex justify-content-between mt-4">
                <a href="contracte.jsp" class="btn btn-secondary">Anulează</a>
                <button type="submit" class="btn" style="background-color: #C2185B; color: white;">Salvează</button>
            </div>
        </form>
    </div>
</body>
</html>
<% if(conn != null) conn.close(); %>