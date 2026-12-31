package my.unisza.uniparcel.service;

import my.unisza.uniparcel.dao.InventoryDAO;
import my.unisza.uniparcel.dao.ParcelDAO;

import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class ParcelService {
    private final ParcelDAO parcelDAO = new ParcelDAO();
    private final InventoryDAO inventoryDAO = new InventoryDAO();

    public List<Map<String, Object>> listForStudent(int studentId) throws ServiceException {
        try {
            return parcelDAO.listByStudent(studentId);
        } catch (SQLException e) {
            throw new ServiceException("Unable to load parcels.");
        }
    }

    public List<Map<String, Object>> listReadyForStudent(int studentId) throws ServiceException {
        try {
            return parcelDAO.listReadyByStudent(studentId);
        } catch (SQLException e) {
            throw new ServiceException("Unable to load ready parcels.");
        }
    }

    public void registerParcel(String trackingNo, int studentId, int staffId, String courier, LocalDate arrivalDate) throws ServiceException {
        if (trackingNo == null || trackingNo.isBlank()) throw new ServiceException("Tracking number is required.");
        if (studentId <= 0) throw new ServiceException("Please select a student.");
        if (courier == null || courier.isBlank()) throw new ServiceException("Courier is required.");
        if (arrivalDate == null) throw new ServiceException("Arrival date is required.");
        String tracking = trackingNo.trim().toUpperCase();
        try {
            if (parcelDAO.trackingExists(tracking)) {
                throw new ServiceException("Tracking number " + tracking + " is already registered.");
            }
            parcelDAO.register(tracking, studentId, staffId, courier.trim(), arrivalDate);
        } catch (SQLException e) {
            throw new ServiceException("Unable to register parcel. Check the details and try again.");
        }
    }

    public void markReady(int parcelId) throws ServiceException {
        try {
            Map<String, Object> p = parcelDAO.findById(parcelId);
            if (p == null) throw new ServiceException("Parcel not found.");
            String status = (String) p.get("ParcelStatus");
            if ("COLLECTED".equals(status)) throw new ServiceException("A collected parcel cannot be changed back to Ready.");
            if ("READY".equals(status)) return;
            if (p.get("LocationID") == null) {
                throw new ServiceException("Assign a storage location in Parcel Inventory before marking this parcel Ready.");
            }
            if (parcelDAO.markReady(parcelId) == 0) {
                throw new ServiceException("Only an Arrived parcel can be marked Ready.");
            }
        } catch (SQLException e) {
            throw new ServiceException("Unable to update parcel status.");
        }
    }

    public Map<String, Object> findByTracking(String trackingNo) throws ServiceException {
        if (trackingNo == null || trackingNo.isBlank()) throw new ServiceException("Enter a tracking number to look up.");
        try {
            Map<String, Object> p = parcelDAO.findByTracking(trackingNo.trim().toUpperCase());
            if (p == null) throw new ServiceException("Parcel not found for tracking number " + trackingNo.trim() + ".");
            return p;
        } catch (SQLException e) {
            throw new ServiceException("Unable to look up parcel location.");
        }
    }

    public List<Map<String, Object>> recentParcels(int limit) throws ServiceException {
        try {
            return parcelDAO.listRecent(limit);
        } catch (SQLException e) {
            throw new ServiceException("Unable to load recent parcels.");
        }
    }

    public List<Map<String, Object>> listForAssignment() throws ServiceException {
        try {
            return parcelDAO.listForAssignment();
        } catch (SQLException e) {
            throw new ServiceException("Unable to load parcels for inventory.");
        }
    }

    public Map<String, Object> counts() throws ServiceException {
        try {
            return parcelDAO.counts();
        } catch (SQLException e) {
            throw new ServiceException("Unable to load parcel statistics.");
        }
    }

    public List<Map<String, Object>> last7Days() throws ServiceException {
        try {
            Map<String, Object> raw = new LinkedHashMap<>();
            for (Map<String, Object> row : parcelDAO.last7DaysCounts()) {
                raw.put(String.valueOf(row.get("D")), ((Number) row.get("C")).intValue());
            }
            LocalDate today = LocalDate.now();
            List<Integer> counts = new ArrayList<>();
            List<LocalDate> dates = new ArrayList<>();
            int max = 1;
            for (int i = 6; i >= 0; i--) {
                LocalDate d = today.minusDays(i);
                int c = raw.containsKey(d.toString()) ? (Integer) raw.get(d.toString()) : 0;
                counts.add(c);
                dates.add(d);
                max = Math.max(max, c);
            }
            List<Map<String, Object>> out = new ArrayList<>();
            for (int i = 0; i < dates.size(); i++) {
                int c = counts.get(i);
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("Day", dates.get(i).format(java.time.format.DateTimeFormatter.ofPattern("EEE")));
                row.put("Count", c);
                row.put("Height", c == 0 ? 4 : Math.max(18, Math.round(c * 130f / max)));
                out.add(row);
            }
            return out;
        } catch (SQLException e) {
            throw new ServiceException("Unable to load parcel chart.");
        }
    }

    public List<Map<String, Object>> zoneUsage() throws ServiceException {
        try {
            List<Map<String, Object>> zones = inventoryDAO.zoneUsage();
            for (Map<String, Object> z : zones) {
                Object pctObj = z.get("UsagePct");
                int pct = pctObj == null ? 0 : ((Number) pctObj).intValue();
                z.put("UsagePct", pct);
                z.put("BarWidth", Math.max(0, Math.min(100, pct)) * 2);
            }
            return zones;
        } catch (SQLException e) {
            throw new ServiceException("Unable to load storage usage.");
        }
    }
}
