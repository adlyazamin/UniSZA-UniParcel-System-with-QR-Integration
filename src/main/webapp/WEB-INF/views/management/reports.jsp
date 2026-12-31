<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="Reports"/>
<c:set var="pageSubtitle" value="Generate operational reports for UniParcel"/>
<c:set var="activeMenu" value="reports"/>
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

      <div class="report-cards">
        <a class="report-card ${type == 'parcel' ? 'active' : ''}" href="${ctx}/management/reports?type=parcel&from=${from}&to=${to}">
          <div class="eyebrow">Parcel and Collection</div>
          <div class="name">Parcel Report</div>
          <div class="desc">Parcels received, ready and collected</div>
        </a>
        <a class="report-card ${type == 'attendance' ? 'active' : ''}" href="${ctx}/management/reports?type=attendance&from=${from}&to=${to}">
          <div class="eyebrow">Attendance</div>
          <div class="name">Attendance Report</div>
          <div class="desc">Daily attendance, lateness and overtime</div>
        </a>
        <a class="report-card ${type == 'payroll' ? 'active' : ''}" href="${ctx}/management/reports?type=payroll&from=${from}&to=${to}">
          <div class="eyebrow">Payroll</div>
          <div class="name">Payroll Report</div>
          <div class="desc">Monthly salary, deductions and net pay</div>
        </a>
      </div>

      <div class="card card-pad mb-2">
        <form method="get" action="${ctx}/management/reports" class="flex flex-wrap" style="gap:12px;align-items:flex-end;">
          <input type="hidden" name="type" value="${type}">
          <div class="form-group" style="margin:0;"><label for="from">From date</label><input type="date" id="from" name="from" value="${from}" required></div>
          <div class="form-group" style="margin:0;"><label for="to">To date</label><input type="date" id="to" name="to" value="${to}" required></div>
          <button type="submit" class="btn">Generate Report</button>
          <button type="submit" class="btn btn-secondary" formaction="${ctx}/management/reports/export">Export PDF</button>
          <div class="help" style="flex:1;min-width:220px;">Export creates a read-only PDF copy of the current preview using the live UniParcel records.</div>
        </form>
      </div>

      <c:if test="${not empty reportError}">
        <div class="alert alert-error"><c:out value="${reportError}"/></div>
      </c:if>

      <c:choose>
        <c:when test="${empty report}">
          <div class="card card-pad empty-state">Choose a report type and date range, then select Generate Report.</div>
        </c:when>
        <c:otherwise>
          <div class="card">
            <div class="card-pad" style="padding-bottom:0;">
              <div class="card-head">
                <div><h2 class="card-title">Preview: ${report.title}</h2><div class="card-sub">${report.fromText} to ${report.toText} &middot; ${report.summary}</div></div>
                <span class="status status-active">${report.rowCount} row(s)</span>
              </div>
            </div>
            <div class="table-wrap">
              <table class="table">
                <thead>
                  <tr><c:forEach var="h" items="${report.headers}"><th><c:out value="${h}"/></th></c:forEach></tr>
                </thead>
                <tbody>
                <c:choose>
                  <c:when test="${report.rowCount == 0}">
                    <tr><td colspan="8" class="empty-state">No records found for the selected date range. Change the dates and generate the report again.</td></tr>
                  </c:when>
                  <c:otherwise>
                    <c:forEach var="row" items="${report.rows}">
                      <tr><c:forEach var="cell" items="${row}"><td><c:out value="${cell}"/></td></c:forEach></tr>
                    </c:forEach>
                  </c:otherwise>
                </c:choose>
                </tbody>
              </table>
            </div>
          </div>
          <div class="info-box mt-2">Reports use live UniParcel records for the selected date range. The PDF export keeps the same columns and adds the generation date.</div>
        </c:otherwise>
      </c:choose>
    </div>
  </div>
</div>
<script src="${ctx}/assets/js/app.js"></script>
</body>
</html>
