package com.db;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DbConnection {
    // Schimba aici cu userul si parola ta de MySQL
    private static final String URL = "jdbc:mysql://localhost:3306/pbd";
    private static final String USER = "root"; 
    private static final String PASSWORD = "Smechera14"; // Pune parola ta aici (poate fi goala "")

    public static Connection getConnection() {
        Connection conn = null;
        try {
            // Incarcam driverul
            Class.forName("com.mysql.cj.jdbc.Driver");
            // Stabilim conexiunea
            conn = DriverManager.getConnection(URL, USER, PASSWORD);
        } catch (ClassNotFoundException | SQLException e) {
            e.printStackTrace();
        }
        return conn;
    }
}