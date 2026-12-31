package my.unisza.uniparcel.service;

import my.unisza.uniparcel.dao.AnnouncementDAO;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;

public class AnnouncementService {
    private final AnnouncementDAO announcementDAO = new AnnouncementDAO();

    public List<Map<String, Object>> listAll() throws ServiceException {
        try {
            return announcementDAO.listAll();
        } catch (SQLException e) {
            throw new ServiceException("Unable to load announcements.");
        }
    }

    public List<Map<String, Object>> listForRole(String role) throws ServiceException {
        try {
            return announcementDAO.listForRole(role);
        } catch (SQLException e) {
            throw new ServiceException("Unable to load announcements.");
        }
    }

    public Map<String, Object> findById(int id) throws ServiceException {
        try {
            return announcementDAO.findById(id);
        } catch (SQLException e) {
            throw new ServiceException("Unable to load announcement.");
        }
    }

    public void save(int managementId, int id, String title, String content, String audience, String status) throws ServiceException {
        if (title == null || title.isBlank()) throw new ServiceException("Announcement title is required.");
        if (content == null || content.isBlank()) throw new ServiceException("Announcement message is required.");
        String aud = audience == null ? "" : audience.trim().toUpperCase();
        if (!aud.equals("ALL") && !aud.equals("STUDENTS") && !aud.equals("STAFF")) {
            throw new ServiceException("Invalid announcement audience.");
        }
        String st = status == null ? "" : status.trim().toUpperCase();
        if (!st.equals("PUBLISHED") && !st.equals("DRAFT")) {
            throw new ServiceException("Invalid announcement status.");
        }
        try {
            if (id > 0) {
                if (announcementDAO.update(id, title.trim(), content.trim(), aud, st) == 0) {
                    throw new ServiceException("Announcement not found.");
                }
            } else {
                announcementDAO.insert(managementId, title.trim(), content.trim(), aud, st);
            }
        } catch (SQLException e) {
            throw new ServiceException("Unable to save announcement.");
        }
    }

    public void archive(int id) throws ServiceException {
        try {
            if (announcementDAO.archive(id) == 0) throw new ServiceException("Announcement not found.");
        } catch (SQLException e) {
            throw new ServiceException("Unable to archive announcement.");
        }
    }
}
