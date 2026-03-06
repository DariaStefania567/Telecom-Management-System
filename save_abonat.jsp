<%@ page import="java.sql.*, com.db.DbConnection" %>
<%
    String id = request.getParameter("id");
    String nume = request.getParameter("nume");
    String prenume = request.getParameter("prenume");
    String email = request.getParameter("email");
    String telefon = request.getParameter("telefon");
    String cnp = request.getParameter("cnp");
    String parola = request.getParameter("parola");

    Connection conn = DbConnection.getConnection();
    PreparedStatement pst;

    if (id == null || id.isEmpty()) {
        // INSERT
        String sql = "INSERT INTO abonati (nume, prenume, email, telefon, cnp, parola) VALUES (?, ?, ?, ?, ?, ?)";
        pst = conn.prepareStatement(sql);
        pst.setString(1, nume);
        pst.setString(2, prenume);
        pst.setString(3, email);
        pst.setString(4, telefon);
        pst.setString(5, cnp);
        pst.setString(6, parola);
    } else {
        // UPDATE
        String sql = "UPDATE abonati SET nume=?, prenume=?, email=?, telefon=?, cnp=?, parola=? WHERE id_abonat=?";
        pst = conn.prepareStatement(sql);
        pst.setString(1, nume);
        pst.setString(2, prenume);
        pst.setString(3, email);
        pst.setString(4, telefon);
        pst.setString(5, cnp);
        pst.setString(6, parola);
        pst.setInt(7, Integer.parseInt(id));
    }

    pst.executeUpdate();
    conn.close();
    
    // Redirect inapoi la lista
    response.sendRedirect("abonati.jsp");
%>