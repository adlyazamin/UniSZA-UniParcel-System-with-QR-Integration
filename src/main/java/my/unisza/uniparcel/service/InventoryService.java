package my.unisza.uniparcel.service;

import my.unisza.uniparcel.dao.InventoryDAO;
import my.unisza.uniparcel.dao.ParcelDAO;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;

public class InventoryService {
    private final InventoryDAO inventoryDAO = new InventoryDAO();
    private final ParcelDAO parcelDAO = new ParcelDAO();

    public List<Map<String, Object>> listLocations() throws ServiceException {
        try {
            return inventoryDAO.listLocations();
        } catch (SQLException e) {
            throw new ServiceException("Unable to load storage locations.");
        }
    }

    public List<Map<String, Object>> listLocationsSimple() throws ServiceException {
        try {
            return inventoryDAO.listLocationsSimple();
        } catch (SQLException e) {
            throw new ServiceException("Unable to load storage locations.");
        }
    }

    public Map<String, Object> findLocation(int id) throws ServiceException {
        try {
            return inventoryDAO.findLocation(id);
        } catch (SQLException e) {
            throw new ServiceException("Unable to load storage location.");
        }
    }

    public List<Map<String, Object>> parcelsForAssignment() throws ServiceException {
        try {
            return parcelDAO.listForAssignment();
        } catch (SQLException e) {
            throw new ServiceException("Unable to load parcels.");
        }
    }

    public void saveLocation(int id, String code, String zone, String shelf, int capacity, String notes) throws ServiceException {
        if (code == null || code.isBlank()) throw new ServiceException("Location code is required.");
        if (zone == null || zone.isBlank()) throw new ServiceException("Zone is required.");
        if (shelf == null || shelf.isBlank()) throw new ServiceException("Shelf is required.");
        if (capacity <= 0) throw new ServiceException("Capacity must be greater than zero.");
        String cleanCode = code.trim().toUpperCase();
        try {
            if (inventoryDAO.codeExists(cleanCode, id)) {
                throw new ServiceException("Location code " + cleanCode + " already exists.");
            }
            if (id > 0) {
                Map<String, Object> existing = inventoryDAO.findLocation(id);
                if (existing == null) throw new ServiceException("Storage location not found.");
                Map<String, Object> occ = my.unisza.uniparcel.config.Database.queryOne(
                    "SELECT COUNT(*) AS C FROM PARCEL WHERE LocationID = ? AND ParcelStatus <> 'COLLECTED'", id);
                int occupied = occ == null ? 0 : ((Number) occ.get("C")).intValue();
                if (capacity < occupied) {
                    throw new ServiceException("Capacity cannot be lower than the " + occupied + " parcels already stored there.");
                }
                inventoryDAO.updateLocation(id, cleanCode, zone.trim(), shelf.trim(), capacity, notes == null ? "" : notes.trim());
            } else {
                inventoryDAO.insertLocation(cleanCode, zone.trim(), shelf.trim(), capacity, notes == null ? "" : notes.trim());
            }
        } catch (SQLException e) {
            throw new ServiceException("Unable to save storage location. Check the details and try again.");
        }
    }

    public void assignParcel(int parcelId, int locationId) throws ServiceException {
        if (parcelId <= 0) throw new ServiceException("Select a parcel.");
        if (locationId <= 0) throw new ServiceException("Select a storage location.");
        try {
            Map<String, Object> parcel = parcelDAO.findById(parcelId);
            if (parcel == null) throw new ServiceException("Parcel not found.");
            if ("COLLECTED".equals(parcel.get("ParcelStatus"))) {
                throw new ServiceException("A collected parcel cannot be moved to a storage location.");
            }
            Map<String, Object> location = inventoryDAO.findLocation(locationId);
            if (location == null) throw new ServiceException("Storage location not found.");
            int capacity = ((Number) location.get("Capacity")).intValue();
            int occupied = inventoryDAO.occupied(locationId, parcelId);
            if (occupied >= capacity) {
                throw new ServiceException("Location " + location.get("LocationCode") + " is full (" + occupied + "/" + capacity + "). Choose another location.");
            }
            inventoryDAO.assignParcel(parcelId, locationId);
        } catch (SQLException e) {
            throw new ServiceException("Unable to assign parcel location.");
        }
    }

    public Map<String, Object> stats() throws ServiceException {
        try {
            return inventoryDAO.locationStats();
        } catch (SQLException e) {
            throw new ServiceException("Unable to load inventory statistics.");
        }
    }
}
