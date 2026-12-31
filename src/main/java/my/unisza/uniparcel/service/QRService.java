package my.unisza.uniparcel.service;

import com.google.zxing.BarcodeFormat;
import com.google.zxing.client.j2se.MatrixToImageWriter;
import com.google.zxing.common.BitMatrix;
import com.google.zxing.qrcode.QRCodeWriter;
import my.unisza.uniparcel.config.Database;
import my.unisza.uniparcel.dao.CollectionDAO;
import my.unisza.uniparcel.dao.ParcelDAO;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.security.SecureRandom;
import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

public class QRService {
    private final CollectionDAO collectionDAO = new CollectionDAO();
    private final ParcelDAO parcelDAO = new ParcelDAO();
    private final SecureRandom random = new SecureRandom();

    public String generateForStudent(int studentId, List<Integer> selectedIds) throws ServiceException {
        if (selectedIds == null || selectedIds.isEmpty()) {
            throw new ServiceException("Select at least one Ready parcel before generating a QR code.");
        }
        Set<Integer> unique = new LinkedHashSet<>(selectedIds);
        try (Connection c = Database.getConnection()) {
            try {
                c.setAutoCommit(false);
                collectionDAO.expireActive(c, studentId);
                for (Integer id : unique) {
                    Map<String, Object> p = parcelDAO.findById(c, id);
                    if (p == null) throw new ServiceException("One of the selected parcels no longer exists.");
                    if (((Number) p.get("StudentID")).intValue() != studentId) {
                        throw new ServiceException("You can only select your own parcels.");
                    }
                    if (!"READY".equals(p.get("ParcelStatus"))) {
                        throw new ServiceException("Parcel " + p.get("TrackingNo") + " is no longer Ready for collection.");
                    }
                    if (p.get("LocationID") == null) {
                        throw new ServiceException("Parcel " + p.get("TrackingNo") + " has no storage location. Please ask staff for help.");
                    }
                }
                String qrCode = newQrCode();
                int txId = collectionDAO.create(c, studentId, qrCode);
                for (Integer id : unique) {
                    collectionDAO.addItem(c, txId, id);
                }
                c.commit();
                return qrCode;
            } catch (ServiceException | SQLException e) {
                c.rollback();
                if (e instanceof ServiceException) throw (ServiceException) e;
                throw new ServiceException("Unable to generate the collection QR. Please try again.");
            } finally {
                c.setAutoCommit(true);
            }
        } catch (SQLException e) {
            throw new ServiceException("Database error while generating the QR code.");
        }
    }

    private String newQrCode() throws SQLException {
        String date = LocalDate.now().format(DateTimeFormatter.BASIC_ISO_DATE);
        for (int i = 0; i < 30; i++) {
            String code = "COL-" + date + "-" + String.format("%04d", random.nextInt(10000));
            if (!collectionDAO.qrExists(code)) return code;
        }
        throw new SQLException("Could not allocate a unique QR code");
    }

    public Map<String, Object> getActiveForStudent(int studentId) throws ServiceException {
        try {
            Map<String, Object> tx = collectionDAO.findActiveByStudent(studentId);
            if (tx == null) return null;
            Map<String, Object> result = new LinkedHashMap<>();
            result.put("tx", tx);
            result.put("items", collectionDAO.listItems(((Number) tx.get("TransactionID")).intValue()));
            return result;
        } catch (SQLException e) {
            throw new ServiceException("Unable to load collection QR.");
        }
    }

    public Map<String, Object> findByCode(String code) throws ServiceException {
        if (code == null || code.isBlank()) throw new ServiceException("Enter or scan a collection QR code.");
        String clean = code.trim().toUpperCase();
        if (clean.startsWith("HTTP")) {
            int idx = clean.lastIndexOf('/');
            if (idx >= 0) clean = clean.substring(idx + 1).toUpperCase();
        }
        try {
            Map<String, Object> tx = collectionDAO.findByQrCode(clean);
            if (tx == null) throw new ServiceException("QR code not recognised. Please check the code or ask the student to generate a new QR.");
            Map<String, Object> result = new LinkedHashMap<>();
            result.put("tx", tx);
            result.put("items", collectionDAO.listItems(((Number) tx.get("TransactionID")).intValue()));
            return result;
        } catch (SQLException e) {
            throw new ServiceException("Unable to verify the QR code.");
        }
    }

    public Map<String, Object> confirmCollection(int transactionId, int staffId) throws ServiceException {
        try (Connection c = Database.getConnection()) {
            try {
                c.setAutoCommit(false);
                Map<String, Object> tx = collectionDAO.lockTransaction(c, transactionId);
                if (tx == null) throw new ServiceException("Collection transaction not found.");
                if (!"ACTIVE".equals(tx.get("Status"))) {
                    throw new ServiceException("This QR code is " + tx.get("Status").toString().toLowerCase() + " and cannot be used again.");
                }
                List<Map<String, Object>> items = collectionDAO.lockItems(c, transactionId);
                if (items.isEmpty()) throw new ServiceException("No parcels are attached to this QR code.");
                List<String> notReady = new ArrayList<>();
                for (Map<String, Object> item : items) {
                    if (!"READY".equals(item.get("ParcelStatus"))) {
                        notReady.add(item.get("TrackingNo") + " (" + item.get("ParcelStatus") + ")");
                    }
                }
                if (!notReady.isEmpty()) {
                    throw new ServiceException("These parcels are no longer Ready: " + String.join(", ", notReady) + ". Ask the student to generate a new QR.");
                }
                LocalDateTime now = LocalDateTime.now();
                collectionDAO.complete(c, transactionId, staffId, now);
                for (Map<String, Object> item : items) {
                    parcelDAO.markCollected(c, ((Number) item.get("ParcelID")).intValue(), now);
                }
                c.commit();
                Map<String, Object> result = new LinkedHashMap<>();
                result.put("transactionId", transactionId);
                result.put("parcelCount", items.size());
                result.put("trackingNumbers", items.stream().map(i -> i.get("TrackingNo")).toList());
                return result;
            } catch (ServiceException | SQLException e) {
                c.rollback();
                if (e instanceof ServiceException) throw (ServiceException) e;
                throw new ServiceException("Unable to confirm collection. No parcel status was changed.");
            } finally {
                c.setAutoCommit(true);
            }
        } catch (SQLException e) {
            throw new ServiceException("Database error while confirming collection.");
        }
    }

    public byte[] qrPng(String text, int size) throws ServiceException {
        try {
            BitMatrix matrix = new QRCodeWriter().encode(text, BarcodeFormat.QR_CODE, size, size);
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            MatrixToImageWriter.writeToStream(matrix, "PNG", out);
            return out.toByteArray();
        } catch (Exception e) {
            throw new ServiceException("Unable to create QR image.");
        }
    }
}
