package my.unisza.uniparcel.model;

import java.io.Serializable;

public class User implements Serializable {
    private int userId;
    private String username;
    private String role;
    private String displayName;
    private int profileId;

    public User() {
    }

    public User(int userId, String username, String role, String displayName, int profileId) {
        this.userId = userId;
        this.username = username;
        this.role = role;
        this.displayName = displayName;
        this.profileId = profileId;
    }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public String getDisplayName() { return displayName; }
    public void setDisplayName(String displayName) { this.displayName = displayName; }

    public int getProfileId() { return profileId; }
    public void setProfileId(int profileId) { this.profileId = profileId; }

    public boolean isStudent() { return "STUDENT".equals(role); }
    public boolean isStaff() { return "STAFF".equals(role); }
    public boolean isManagement() { return "MANAGEMENT".equals(role); }
    public String getRoleLabel() {
        if (isStudent()) return "Student";
        if (isStaff()) return "Staff";
        return "Management";
    }

    public String getInitials() {
        if (displayName == null || displayName.isBlank()) return "U";
        String[] parts = displayName.trim().split("\\s+");
        String a = parts[0].substring(0, 1);
        String b = parts.length > 1 ? parts[1].substring(0, 1) : "";
        return (a + b).toUpperCase();
    }

    public String getFirstName() {
        if (displayName == null || displayName.isBlank()) return username;
        return displayName.trim().split("\\s+")[0];
    }
    public String getDashboardPath() {
        if (isStudent()) return "/student/dashboard";
        if (isStaff()) return "/staff/dashboard";
        return "/management/dashboard";
    }
}
