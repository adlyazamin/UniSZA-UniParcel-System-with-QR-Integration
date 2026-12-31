package my.unisza.uniparcel.service;

import my.unisza.uniparcel.dao.UserDAO;
import my.unisza.uniparcel.model.User;
import org.mindrot.jbcrypt.BCrypt;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;

public class AuthService {
    private final UserDAO userDAO = new UserDAO();

    public User login(String username, String password) throws ServiceException {
        if (username == null || username.isBlank() || password == null || password.isBlank()) {
            throw new ServiceException("Username and password are required.");
        }
        try {
            Map<String, Object> row = userDAO.findForLogin(username.trim());
            if (row == null) {
                throw new ServiceException("Incorrect username or password.");
            }
            String hash = (String) row.get("PasswordHash");
            if (hash == null || !BCrypt.checkpw(password, hash)) {
                throw new ServiceException("Incorrect username or password.");
            }
            if (!"ACTIVE".equals(row.get("AccountStatus"))) {
                throw new ServiceException("This account is disabled. Please contact UniParcel management.");
            }
            return new User(
                ((Number) row.get("UserID")).intValue(),
                (String) row.get("Username"),
                (String) row.get("Role"),
                (String) row.get("DisplayName"),
                row.get("ProfileID") == null ? 0 : ((Number) row.get("ProfileID")).intValue()
            );
        } catch (SQLException e) {
            throw new ServiceException("Database error while signing in. Please try again.");
        }
    }

    public void changePassword(int userId, String current, String newPassword, String confirm) throws ServiceException {
        if (current == null || current.isBlank() || newPassword == null || newPassword.isBlank()) {
            throw new ServiceException("All password fields are required.");
        }
        if (newPassword.length() < 8) {
            throw new ServiceException("New password must be at least 8 characters.");
        }
        if (!newPassword.equals(confirm)) {
            throw new ServiceException("New password and confirmation do not match.");
        }
        try {
            Map<String, Object> row = userDAO.findById(userId);
            if (row == null || !BCrypt.checkpw(current, (String) row.get("PasswordHash"))) {
                throw new ServiceException("Current password is incorrect.");
            }
            userDAO.updatePassword(userId, BCrypt.hashpw(newPassword, BCrypt.gensalt(10)));
        } catch (SQLException e) {
            throw new ServiceException("Database error while changing password.");
        }
    }

    public List<Map<String, Object>> listUsers() throws ServiceException {
        try {
            return userDAO.listUsers();
        } catch (SQLException e) {
            throw new ServiceException("Unable to load users.");
        }
    }

    public void createUser(int actingUserId, String username, String password, String role,
                           String name, String email, String phone, String programme, String position) throws ServiceException {
        String u = username == null ? "" : username.trim();
        String n = name == null ? "" : name.trim();
        String e = email == null ? "" : email.trim();
        String ph = phone == null ? "" : phone.trim();
        String prog = programme == null ? "" : programme.trim();
        String pos = position == null ? "" : position.trim();
        String r = role == null ? "" : role.trim();

        if (u.isEmpty()) throw new ServiceException("Username is required.");
        if (password == null || password.length() < 8) {
            throw new ServiceException("A password of at least 8 characters is required.");
        }
        if (n.isEmpty()) throw new ServiceException("Full name is required.");
        if (e.isEmpty()) throw new ServiceException("Email is required.");
        if (!r.equals("STUDENT") && !r.equals("STAFF") && !r.equals("MANAGEMENT")) {
            throw new ServiceException("Choose a valid role: Student, Staff or Management.");
        }
        if (!r.equals("STUDENT") && pos.isEmpty()) {
            throw new ServiceException("Position is required for staff and management accounts.");
        }
        if (r.equals("STUDENT") && prog.isEmpty()) {
            throw new ServiceException("Programme is required for student accounts.");
        }
        if (!e.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")) {
            throw new ServiceException("Please enter a valid email address.");
        }
        try {
            if (userDAO.usernameExists(u)) {
                throw new ServiceException("That username is already in use.");
            }
            String hash = BCrypt.hashpw(password, BCrypt.gensalt(10));
            userDAO.createUser(u, hash, r, "ACTIVE", n, e, ph, prog, pos);
        } catch (SQLException ex) {
            throw new ServiceException("Unable to create the account. Check that the username is unique.");
        }
    }

    public void setStatus(int actingUserId, int targetUserId, String status) throws ServiceException {
        if (actingUserId == targetUserId && "DISABLED".equals(status)) {
            throw new ServiceException("You cannot disable your own account.");
        }
        if (!"ACTIVE".equals(status) && !"DISABLED".equals(status)) {
            throw new ServiceException("Invalid account status.");
        }
        try {
            userDAO.setStatus(targetUserId, status);
        } catch (SQLException e) {
            throw new ServiceException("Unable to update account status.");
        }
    }
}
