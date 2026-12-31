package my.unisza.uniparcel.dao;

import my.unisza.uniparcel.config.Database;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;

public class InventoryDAO {

    public List<Map<String, Object>> listLocations() throws SQLException {
        return Database.query(
            "SELECT l.LocationID, l.LocationCode, l.Zone, l.Shelf, l.Capacity, l.Notes, " +
            "COUNT(p.ParcelID) AS Occupied, " +
            "ROUND(COUNT(p.ParcelID) * 100 / l.Capacity) AS UsagePct, " +
            "CASE WHEN COUNT(p.ParcelID) >= l.Capacity THEN 'Almost full' " +
            "WHEN COUNT(p.ParcelID) * 100 / l.Capacity >= 85 THEN 'Almost full' ELSE 'Available' END AS StatusLabel " +
            "FROM STORAGE_LOCATION l " +
            "LEFT JOIN PARCEL p ON p.LocationID = l.LocationID AND p.ParcelStatus <> 'COLLECTED' " +
            "GROUP BY l.LocationID, l.LocationCode, l.Zone, l.Shelf, l.Capacity, l.Notes " +
            "ORDER BY l.Zone, l.LocationCode");
    }

    public List<Map<String, Object>> listLocationsSimple() throws SQLException {
        return Database.query(
            "SELECT l.LocationID, l.LocationCode, l.Zone, l.Shelf, l.Capacity, " +
            "COUNT(p.ParcelID) AS Occupied, (l.Capacity - COUNT(p.ParcelID)) AS Free " +
            "FROM STORAGE_LOCATION l LEFT JOIN PARCEL p ON p.LocationID = l.LocationID AND p.ParcelStatus <> 'COLLECTED' " +
            "GROUP BY l.LocationID, l.LocationCode, l.Zone, l.Shelf, l.Capacity ORDER BY l.Zone, l.LocationCode");
    }

    public Map<String, Object> findLocation(int id) throws SQLException {
        return Database.queryOne("SELECT * FROM STORAGE_LOCATION WHERE LocationID = ?", id);
    }

    public Map<String, Object> findByCode(String code) throws SQLException {
        return Database.queryOne("SELECT * FROM STORAGE_LOCATION WHERE LocationCode = ?", code);
    }

    public boolean codeExists(String code, int excludeId) throws SQLException {
        return Database.queryOne("SELECT 1 AS X FROM STORAGE_LOCATION WHERE LocationCode = ? AND LocationID <> ?", code, excludeId) != null;
    }

    public int insertLocation(String code, String zone, String shelf, int capacity, String notes) throws SQLException {
        return Database.insert(
            "INSERT INTO STORAGE_LOCATION (LocationCode, Zone, Shelf, Capacity, Notes) VALUES (?, ?, ?, ?, ?)",
            code, zone, shelf, capacity, notes);
    }

    public int updateLocation(int id, String code, String zone, String shelf, int capacity, String notes) throws SQLException {
        return Database.update(
            "UPDATE STORAGE_LOCATION SET LocationCode = ?, Zone = ?, Shelf = ?, Capacity = ?, Notes = ? WHERE LocationID = ?",
            code, zone, shelf, capacity, notes, id);
    }

    public int occupied(int locationId, int excludeParcelId) throws SQLException {
        Map<String, Object> row = Database.queryOne(
            "SELECT COUNT(*) AS C FROM PARCEL WHERE LocationID = ? AND ParcelStatus <> 'COLLECTED' AND ParcelID <> ?",
            locationId, excludeParcelId);
        return row == null ? 0 : ((Number) row.get("C")).intValue();
    }

    public int assignParcel(int parcelId, Integer locationId) throws SQLException {
        if (locationId == null) {
            return Database.update("UPDATE PARCEL SET LocationID = NULL WHERE ParcelID = ?", parcelId);
        }
        return Database.update("UPDATE PARCEL SET LocationID = ? WHERE ParcelID = ?", locationId, parcelId);
    }

    public List<Map<String, Object>> zoneUsage() throws SQLException {
        return Database.query(
            "SELECT l.Zone, SUM(l.Capacity) AS Capacity, COUNT(p.ParcelID) AS Occupied, " +
            "ROUND(COUNT(p.ParcelID) * 100 / SUM(l.Capacity)) AS UsagePct " +
            "FROM STORAGE_LOCATION l LEFT JOIN PARCEL p ON p.LocationID = l.LocationID AND p.ParcelStatus <> 'COLLECTED' " +
            "GROUP BY l.Zone ORDER BY l.Zone");
    }

    public Map<String, Object> locationStats() throws SQLException {
        return Database.queryOne("SELECT COUNT(DISTINCT Zone) AS Zones, COUNT(*) AS Locations, COALESCE(SUM(Capacity),0) AS Capacity FROM STORAGE_LOCATION");
    }
}
