package gr.edu.aueb.db;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

// Klasi gia ti syndesi me ti vasi dedomenon MySQL (university_db)
public class DBconnection {
    // Stoixeia syndesis me ti vasi
    private static final String URL = "jdbc:mysql://localhost:3306/university_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    private static final String USER = "root";
    private static final String PASSWORD = "zaq1xsw2cde3!A";

    // Fortosi tou MySQL JDBC driver mia fora, kata to prwto load tis klasis
    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
        }
    }

    // Epistrefei nea syndesi pros ti vasi (tin kaloun ola ta servlets)
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
