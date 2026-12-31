package my.unisza.uniparcel.dao;

import my.unisza.uniparcel.config.Database;
import my.unisza.uniparcel.model.User;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

public class UserDAO {

    public Map<String, Object> findForLogin(String username) throws SQLException {
        return Database.queryOne(
            "SELECT u.UserID, u.Username, u.PasswordHash, u.Role, u.AccountStatus, " +
            "CASE u.Role WHEN 'STUDENT' THEN s.StudentID WHEN 'STAFF' THEN st.StaffID ELSE m.ManagementID END AS ProfileID, " +
            "CASE u.Role WHEN 'STUDENT' THEN s.Name WHEN 'STAFF' THEN st.Name ELSE m.Name END AS DisplayName " +
            "FROM USER u " +
            "LEFT JOIN STUDENT s ON s.UserID = u.UserID " +
            "LEFT JOIN STAFF st ON st.UserID = u.UserID " +
            "LEFT JOIN MANAGEMENT m ON m.UserID = u.UserID " +
            "WHERE u.Username = ?", username);
    }

    public Map<String, Object> findById(int userId) throws SQLException {
        return Database.queryOne("SELECT UserID, Username, PasswordHash, Role, AccountStatus FROM USER WHERE UserID = ?", userId);
    }

    public void updatePassword(int userId, String hash) throws SQLException {
        Database.update("UPDATE USER SET PasswordHash = ? WHERE UserID = ?", hash, userId);
    }

    public List<Map<String, Object>> listUsers() throws SQLException {
        return Database.query(
            "SELECT u.UserID, u.Username, u.Role, u.AccountStatus, " +
            "COALESCE(s.Name, st.Name, m.Name) AS DisplayName, " +
            "COALESCE(s.Email, st.Email, m.Email) AS Email, " +
            "u.CreatedAt " +
            "FROM USER u " +
            "LEFT JOIN STUDENT s ON s.UserID = u.UserID " +
            "LEFT JOIN STAFF st ON st.UserID = u.UserID " +
            "LEFT JOIN MANAGEMENT m ON m.UserID = u.UserID " +
            "ORDER BY FIELD(u.Role, 'STUDENT', 'STAFF', 'MANAGEMENT'), u.Username");
    }

    public boolean usernameExists(String username) throws SQLException {
        Map<String, Object> row = Database.queryOne("SELECT 1 AS X FROM USER WHERE Username = ?", username);
        return row != null;
    }

    public int createUser(String username, String passwordHash, String role, String status,
                          String name, String email, String phone, String programme, String position) throws SQLException {
        try (Connection c = Database.getConnection()) {
            try {
                c.setAutoCommit(false);
                int userId = Database.insert(c,
                    "INSERT INTO USER (Username, PasswordHash, Role, AccountStatus) VALUES (?, ?, ?, ?)",
                    username, passwordHash, role, status);
                if ("STUDENT".equals(role)) {
                    Database.insert(c,
                        "INSERT INTO STUDENT (UserID, Name, Email, Phone, Programme, BlockRoom) VALUES (?, ?, ?, ?, ?, ?)",
                        userId, name, email, phone, programme, null);
                } else if ("STAFF".equals(role)) {
                    Database.insert(c,
                        "INSERT INTO STAFF (UserID, Name, Email, Phone, Position) VALUES (?, ?, ?, ?, ?)",
                        userId, name, email, phone, position);
                } else {
                    Database.insert(c,
                        "INSERT INTO MANAGEMENT (UserID, Name, Email, Phone, Position) VALUES (?, ?, ?, ?, ?)",
                        userId, name, email, phone, position);
                }
                c.commit();
                return userId;
            } catch (Exception e) {
                c.rollback();
                throw e;
            } finally {
                c.setAutoCommit(true);
            }
        }
    }

    public int setStatus(int userId, String status) throws SQLException {
        return Database.update("UPDATE USER SET AccountStatus = ? WHERE UserID = ?", status, userId);
    }

    public List<Map<String, Object>> activeByRole(String role) throws SQLException {
        return Database.query("SELECT UserID, Username FROM USER WHERE Role = ? AND AccountStatus = 'ACTIVE' ORDER BY Username", role);
    }

    public List<Map<String, Object>> allStudents() throws SQLException {
        return Database.query("SELECT StudentID, Name, Email, Programme FROM STUDENT ORDER BY Name");
    }

    public List<Map<String, Object>> allStaff() throws SQLException {
        return Database.query("SELECT StaffID, Name, Position FROM STAFF ORDER BY Name");
    }
}
