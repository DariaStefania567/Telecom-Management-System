<%@ page import="java.sql.*, com.db.DbConnection" %>
<%
    String id = request.getParameter("id");
    
    if(id != null) {
        Connection conn = DbConnection.getConnection();
        if(conn != null) {
            // Folosim PreparedStatement pentru securitate
            PreparedStatement pst = conn.prepareStatement("DELETE FROM servicii WHERE id_serviciu=?");
            pst.setString(1, id);
            pst.executeUpdate();
            conn.close();
        }
    }
    
    // Redirect inapoi la lista de servicii
    response.sendRedirect("servicii.jsp");
%>