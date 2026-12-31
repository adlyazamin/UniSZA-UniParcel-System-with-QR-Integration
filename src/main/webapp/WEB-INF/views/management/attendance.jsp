<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="Staff Attendance"/>
<c:set var="pageSubtitle" value="Daily attendance and overtime records"/>
<c:set var="activeMenu" value="attendance"/>
<c:set var="fStaff" value="${empty editRecord ? '' : editRecord.StaffID}"/>
<c:set var="fDate" value="${empty editRecord ? workDate : editRecord.WorkDateRaw}"/>
<c:set var="fIn" value="${empty editRecord ? '' : editRecord.ClockInRaw}"/>
<c:set var="fOut" value="${empty editRecord ? '' : editRecord.ClockOutRaw}"/>
<c:set var="fStatus" value="${empty editRecord ? 'PRESENT' : editRecord.Status}"/>
<c:set var="fNotes" value="${empty editRecord ? '' : editRecord.Notes}"/>
<!DOCTYPE html>
<html lang="en">
<%@ include file="/WEB-INF/views/includes/head.jspf" %>
<body>
<div class="app-shell">
  <%@ include file="/WEB-INF/views/includes/management-sidebar.jspf" %>
  <div class="main">
    <%@ include file="/WEB-INF/views/includes/topbar.jspf" %>
    <div class="content">
      <%@ include file="/WEB-INF/views/includes/flash.jspf" %>

      <div class="card card-pad mb-2">
        <div class="flex-between flex-wrap">
          <form method="get" action="${ctx}/management/attendance" class="search-row">
            <div class="form-group">
              <label for="month">Month</label>
              <input type="month" id="month" name="month" value="${month}">
            </div>
            <button type="submit" class="btn">View Month</button>
          </form>
          <div class="flex">
            <span class="audience-badge">${monthLabel}</span>
            <span class="small muted">${stats.Records} record(s)</span>
          </div>
        </div>
      </div>

      <div class="grid grid-4 mb-2">
        <div class="stat-card"><div class="label">Present</div><div class="value">${stats.PresentDays}</div><div class="sub">Records in ${monthLabel}</div></div>
        <div class="stat-card"><div class="label">Late</div><div class="value">${stats.LateDays}</div><div class="sub">Late arrivals recorded</div></div>
        <div class="stat-card"><div class="label">Absent / leave</div><div class="value">${stats.AbsentDays + stats.LeaveDays}</div><div class="sub">${stats.LeaveDays} approved leave</div></div>
        <div class="stat-card"><div class="label">Overtime</div><div class="value accent"><fmt:formatNumber value="${stats.OvertimeHours}" minFractionDigits="2" maxFractionDigits="2"/> h</div><div class="sub">Total hours above 8 per day</div></div>
      </div>

      <div class="grid grid-side-main">
        <div class="card card-pad">
          <h2 class="card-title">${empty editRecord ? 'Record attendance' : 'Edit attendance record'}</h2>
          <c:if test="${not empty editRecord}">
            <div class="warn-box mb-2">Editing the record for <strong><c:out value="${editRecord.StaffName}"/></strong> on <c:out value="${editRecord.WorkDateRaw}"/>. Saving replaces the same staff and date record.</div>
          </c:if>
          <form method="post" action="${ctx}/management/attendance">
            <div class="form-group">
              <label for="staffId">Staff member</label>
              <select id="staffId" name="staffId" required>
                <option value="">Select staff</option>
                <c:forEach var="s" items="${staff}">
                  <option value="${s.StaffID}" ${fStaff == s.StaffID ? 'selected' : ''}><c:out value="${s.Name}"/> - <c:out value="${s.Position}"/></option>
                </c:forEach>
              </select>
            </div>
            <div class="form-group">
              <label for="workDate">Work date</label>
              <input type="date" id="workDate" name="workDate" value="${fDate}" required>
            </div>
            <div class="form-grid">
              <div class="form-group">
                <label for="clockIn">Clock in</label>
                <input type="time" id="clockIn" name="clockIn" value="${fIn}">
              </div>
              <div class="form-group">
                <label for="clockOut">Clock out</label>
                <input type="time" id="clockOut" name="clockOut" value="${fOut}">
              </div>
            </div>
            <div class="form-group">
              <label for="attendanceStatus">Status</label>
              <select id="attendanceStatus" name="status" required>
                <option value="PRESENT" ${fStatus == 'PRESENT' ? 'selected' : ''}>Present</option>
                <option value="LATE" ${fStatus == 'LATE' ? 'selected' : ''}>Late</option>
                <option value="ABSENT" ${fStatus == 'ABSENT' ? 'selected' : ''}>Absent</option>
                <option value="LEAVE" ${fStatus == 'LEAVE' ? 'selected' : ''}>Approved leave</option>
              </select>
            </div>
            <div class="form-group">
              <label for="notes">Notes</label>
              <input type="text" id="notes" name="notes" value="${fNotes}" placeholder="Optional">
            </div>
            <div class="form-actions">
              <button type="submit" class="btn">${empty editRecord ? 'Save Attendance' : 'Update Record'}</button>
              <c:if test="${not empty editRecord}"><a class="btn btn-secondary" href="${ctx}/management/attendance?month=${month}">Cancel</a></c:if>
            </div>
          </form>
          <div class="help mt-2">Overtime is calculated automatically from the clock-in and clock-out times using 8 standard hours per day.</div>
        </div>

        <div class="card">
          <div class="card-pad" style="padding-bottom:0;">
            <div class="card-head"><div><h2 class="card-title">Attendance records - ${monthLabel}</h2><div class="card-sub">Latest records first</div></div></div>
          </div>
          <div class="table-wrap">
            <table class="table">
              <thead><tr><th>Staff</th><th>Date</th><th>Clock in</th><th>Clock out</th><th>Status</th><th>Overtime</th><th>Recorded by</th><th>Action</th></tr></thead>
              <tbody>
              <c:choose>
                <c:when test="${empty records}"><tr><td colspan="8" class="empty-state">No attendance records for ${monthLabel}.</td></tr></c:when>
                <c:otherwise>
                  <c:forEach var="a" items="${records}">
                    <tr>
                      <td class="strong"><c:out value="${a.StaffName}"/></td>
                      <td class="muted"><c:out value="${a.WorkDateText}"/></td>
                      <td><c:out value="${a.ClockInText}"/></td>
                      <td><c:out value="${a.ClockOutText}"/></td>
                      <td><span class="status status-${a.Status == 'PRESENT' ? 'present' : (a.Status == 'LATE' ? 'late' : 'absent')}">${a.Status}</span></td>
                      <td><fmt:formatNumber value="${a.OvertimeHours}" minFractionDigits="2" maxFractionDigits="2"/> h</td>
                      <td class="muted"><c:out value="${a.RecordedBy}"/></td>
                      <td><a class="btn btn-sm btn-secondary" href="${ctx}/management/attendance?month=${month}&edit=${a.AttendanceID}">Edit</a></td>
                    </tr>
                  </c:forEach>
                </c:otherwise>
              </c:choose>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  </div>
</div>
<script src="${ctx}/assets/js/app.js"></script>
</body>
</html>
