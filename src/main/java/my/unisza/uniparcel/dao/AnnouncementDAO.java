package my.unisza.uniparcel.dao;

import my.unisza.uniparcel.config.Database;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;

public class AnnouncementDAO {

    public List<Map<String, Object>> listAll() throws SQLException {
        return Database.query(
            "SELECT a.AnnouncementID, a.ManagementID, a.Title, a.Content, a.Audience, " +
            "CASE a.Audience WHEN 'ALL' THEN 'All users' WHEN 'STUDENTS' THEN 'Students' ELSE 'Staff' END AS AudienceLabel, " +
            "a.PostedAt, DATE_FORMAT(a.PostedAt, '%d %b %Y, %h:%i %p') AS PostedAtText, a.Status, m.Name AS PostedBy " +
            "FROM ANNOUNCEMENT a JOIN MANAGEMENT m ON m.ManagementID = a.ManagementID " +
            "ORDER BY FIELD(a.Status, 'PUBLISHED', 'DRAFT', 'ARCHIVED'), a.PostedAt DESC, a.AnnouncementID DESC");
    }

    public List<Map<String, Object>> listForRole(String role) throws SQLException {
        String audience = "STUDENT".equals(role) ? "STUDENTS" : "STAFF";
        return Database.query(
            "SELECT a.AnnouncementID, a.Title, a.Content, a.Audience, a.PostedAt, " +
            "DATE_FORMAT(a.PostedAt, '%d %b %Y, %h:%i %p') AS PostedAtText, m.Name AS PostedBy " +
            "FROM ANNOUNCEMENT a JOIN MANAGEMENT m ON m.ManagementID = a.ManagementID " +
            "WHERE a.Status = 'PUBLISHED' AND a.Audience IN ('ALL', ?) ORDER BY a.PostedAt DESC, a.AnnouncementID DESC", audience);
    }

    public Map<String, Object> findById(int id) throws SQLException {
        return Database.queryOne("SELECT * FROM ANNOUNCEMENT WHERE AnnouncementID = ?", id);
    }

    public int insert(int managementId, String title, String content, String audience, String status) throws SQLException {
        return Database.insert(
            "INSERT INTO ANNOUNCEMENT (ManagementID, Title, Content, Audience, PostedAt, Status) VALUES (?, ?, ?, ?, NOW(), ?)",
            managementId, title, content, audience, status);
    }

    public int update(int id, String title, String content, String audience, String status) throws SQLException {
        if ("PUBLISHED".equals(status)) {
            return Database.update(
                "UPDATE ANNOUNCEMENT SET Title = ?, Content = ?, Audience = ?, Status = ?, PostedAt = NOW() WHERE AnnouncementID = ?",
                title, content, audience, status, id);
        }
        return Database.update(
            "UPDATE ANNOUNCEMENT SET Title = ?, Content = ?, Audience = ?, Status = ? WHERE AnnouncementID = ?",
            title, content, audience, status, id);
    }

    public int archive(int id) throws SQLException {
        return Database.update("UPDATE ANNOUNCEMENT SET Status = 'ARCHIVED' WHERE AnnouncementID = ?", id);
    }

    public Map<String, Object> stats() throws SQLException {
        return Database.queryOne(
            "SELECT COUNT(*) AS Total, COALESCE(SUM(Status = 'PUBLISHED'), 0) AS Published, " +
            "COALESCE(SUM(Status = 'DRAFT'), 0) AS Drafts, COALESCE(SUM(Status = 'ARCHIVED'), 0) AS Archived FROM ANNOUNCEMENT");
    }
}
