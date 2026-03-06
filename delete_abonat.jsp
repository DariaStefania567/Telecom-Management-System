<%@ page import="java.sql.*, com.db.DbConnection" %>
<%
    String id = request.getParameter("id");
    if(id != null) {
        Connection conn = DbConnection.getConnection();
        PreparedStatement pst = conn.prepareStatement("DELETE FROM abonati WHERE id_abonat=?");
        pst.setString(1, id);
        pst.executeUpdate();
        conn.close();
    }
    response.sendRedirect("abonati.jsp");
%>