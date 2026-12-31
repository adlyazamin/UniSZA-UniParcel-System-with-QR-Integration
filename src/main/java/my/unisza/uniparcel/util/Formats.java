package my.unisza.uniparcel.util;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.text.DecimalFormat;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.Locale;

public final class Formats {
    private static final DateTimeFormatter DATE = DateTimeFormatter.ofPattern("dd MMM yyyy", Locale.ENGLISH);
    private static final DateTimeFormatter DATE_TIME = DateTimeFormatter.ofPattern("dd MMM yyyy, hh:mm a", Locale.ENGLISH);
    private static final DateTimeFormatter TIME = DateTimeFormatter.ofPattern("hh:mm a", Locale.ENGLISH);
    private static final DateTimeFormatter MONTH = DateTimeFormatter.ofPattern("MMMM yyyy", Locale.ENGLISH);
    private static final DecimalFormat MONEY = new DecimalFormat("#,##0.00");

    private Formats() {
    }

    public static String money(Object value) {
        if (value == null) return "0.00";
        BigDecimal bd = value instanceof BigDecimal ? (BigDecimal) value : new BigDecimal(value.toString());
        return MONEY.format(bd.setScale(2, RoundingMode.HALF_UP));
    }

    public static String rm(Object value) {
        return "RM " + money(value);
    }

    public static BigDecimal decimal(Object value) {
        if (value == null) return BigDecimal.ZERO;
        if (value instanceof BigDecimal) return (BigDecimal) value;
        return new BigDecimal(value.toString());
    }

    public static BigDecimal moneyValue(String text) {
        if (text == null || text.isBlank()) throw new IllegalArgumentException("Amount is required");
        BigDecimal v = new BigDecimal(text.trim()).setScale(2, RoundingMode.HALF_UP);
        return v;
    }

    public static String date(Object value) {
        if (value == null) return "-";
        if (value instanceof LocalDate) return ((LocalDate) value).format(DATE);
        if (value instanceof java.sql.Date) return ((java.sql.Date) value).toLocalDate().format(DATE);
        return value.toString();
    }

    public static String dateTime(Object value) {
        if (value == null) return "-";
        if (value instanceof LocalDateTime) return ((LocalDateTime) value).format(DATE_TIME);
        if (value instanceof java.sql.Timestamp) return ((java.sql.Timestamp) value).toLocalDateTime().format(DATE_TIME);
        return value.toString();
    }

    public static String time(Object value) {
        if (value == null) return "-";
        if (value instanceof LocalTime) return ((LocalTime) value).format(TIME);
        if (value instanceof java.sql.Time) return ((java.sql.Time) value).toLocalTime().format(TIME);
        return value.toString();
    }

    public static String monthLabel(Object month, Object year) {
        try {
            int m = Integer.parseInt(String.valueOf(month));
            int y = Integer.parseInt(String.valueOf(year));
            return YearMonth.of(y, m).format(MONTH);
        } catch (Exception e) {
            return "-";
        }
    }

    public static String monthLabel(String yyyyMm) {
        try {
            return YearMonth.parse(yyyyMm).format(MONTH);
        } catch (Exception e) {
            return yyyyMm;
        }
    }

    public static LocalDate parseDate(String text) {
        if (text == null || text.isBlank()) return null;
        try {
            return LocalDate.parse(text.trim());
        } catch (DateTimeParseException e) {
            throw new IllegalArgumentException("Invalid date: " + text);
        }
    }

    public static LocalTime parseTime(String text) {
        if (text == null || text.isBlank()) return null;
        String t = text.trim();
        if (t.length() == 5) t = t + ":00";
        try {
            return LocalTime.parse(t);
        } catch (DateTimeParseException e) {
            throw new IllegalArgumentException("Invalid time: " + text);
        }
    }

    public static String safe(Object value) {
        return value == null ? "" : value.toString();
    }
}
