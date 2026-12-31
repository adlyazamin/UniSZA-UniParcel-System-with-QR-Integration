<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="Management Dashboard"/>
<c:set var="pageSubtitle" value="UniParcel operations overview"/>
<c:set var="activeMenu" value="dashboard"/>
<c:set var="topbarActionText" value="Generate Report"/>
<c:set var="topbarActionLink" value="/management/reports"/>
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
      <div class="grid grid-4 mb-2">
        <div class="stat-card"><div class="label">Total parcels</div><div class="value">${counts.Total}</div><div class="sub">${counts.Arrived} currently arrived</div></div>
        <div class="stat-card"><div class="label">Ready for collection</div><div class="value accent">${counts.Ready}</div><div class="sub">Available for QR collection</div></div>
        <div class="stat-card"><div class="label">Collected</div><div class="value">${counts.Collected}</div><div class="sub">Verified handovers</div></div>
        <div class="stat-card"><div class="label">Payroll (${payrollSnapshot.Label})</div><div class="value" style="font-size:21px;">RM <fmt:formatNumber value="${payrollSnapshot.NetPay}" minFractionDigits="2" maxFractionDigits="2"/></div>
          <div class="sub">${payrollSnapshot.Drafts > 0 ? payrollSnapshot.Drafts.concat(' draft record(s)') : (payrollSnapshot.Finalised > 0 ? payrollSnapshot.Finalised.concat(' finalised record(s)') : 'Not generated yet')}</div></div>
      </div>

      <div class="grid grid-main-side mb-2">
        <div class="card card-pad">
          <div class="card-head"><div><h2 class="card-title">Parcels received (last 7 days)</h2><div class="card-sub">Daily parcel arrivals</div></div></div>
          <div class="bar-chart" style="height:170px;">
            <c:forEach var="d" items="${days}" varStatus="loop">
              <div class="bar-item">
                <span class="bar-value">${d.Count}</span>
                <div class="bar ${loop.last ? 'today' : ''}" style="height:${d.Height}px;"></div>
                <span class="bar-label">${d.Day}</span>
              </div>
            </c:forEach>
          </div>
        </div>
        <div class="card card-pad">
          <div class="card-head"><div><h2 class="card-title">Storage usage by zone</h2><div class="card-sub">Occupied slots out of capacity</div></div></div>
          <c:choose>
            <c:when test="${empty zones}"><div class="empty-state">No storage zones configured.</div></c:when>
            <c:otherwise>
              <c:forEach var="z" items="${zones}">
                <div class="zone-row">
                  <div class="flex-between"><span class="bold">${z.Zone}</span><span class="muted">${z.Occupied} / ${z.Capacity}</span></div>
                  <div class="progress"><div class="progress-bar ${z.UsagePct >= 75 ? 'high' : ''}" style="width:${z.UsagePct}%;"></div></div>
                </div>
              </c:forEach>
            </c:otherwise>
          </c:choose>
        </div>
      </div>

      <div class="grid grid-main-side">
        <div class="card card-pad">
          <div class="card-head"><div><h2 class="card-title">Latest attendance</h2><div class="card-sub">Most recent daily records</div></div><a class="small" href="${ctx}/management/attendance">View attendance</a></div>
          <div class="table-wrap">
            <table class="table">
              <thead><tr><th>Staff</th><th>Date</th><th>Clock in</th><th>Status</th></tr></thead>
              <tbody>
              <c:choose>
                <c:when test="${empty recentAttendance}"><tr><td colspan="4" class="empty-state">No attendance records yet.</td></tr></c:when>
                <c:otherwise>
                  <c:forEach var="a" items="${recentAttendance}">
                    <tr>
                      <td class="strong"><c:out value="${a.StaffName}"/></td>
                      <td class="muted"><c:out value="${a.WorkDateText}"/></td>
                      <td><c:out value="${a.ClockInText}"/></td>
                      <td><span class="status status-${a.Status == 'PRESENT' ? 'present' : (a.Status == 'LATE' ? 'late' : 'absent')}">${a.Status}</span></td>
                    </tr>
                  </c:forEach>
                </c:otherwise>
              </c:choose>
              </tbody>
            </table>
          </div>
        </div>
        <div class="card card-pad">
          <div class="card-head"><div><h2 class="card-title">Pending actions</h2><div class="card-sub">Items to review</div></div></div>
          <c:choose>
            <c:when test="${empty pendingActions}"><div class="empty-state">Nothing needs attention right now.</div></c:when>
            <c:otherwise>
              <c:forEach var="a" items="${pendingActions}">
                <a class="pending-item" href="${ctx}${a.link}">
                  <div class="title"><c:out value="${a.title}"/></div>
                  <div class="link"><c:out value="${a.linkText}"/></div>
                </a>
              </c:forEach>
            </c:otherwise>
          </c:choose>
        </div>
      </div>
    </div>
  </div>
</div>
<script src="${ctx}/assets/js/app.js"></script>
</body>
</html>
