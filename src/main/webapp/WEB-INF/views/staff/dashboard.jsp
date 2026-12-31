<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="Staff Dashboard"/>
<c:set var="pageSubtitle" value="Counter operations at UniParcel"/>
<c:set var="activeMenu" value="dashboard"/>
<c:set var="topbarActionText" value="Scan QR"/>
<c:set var="topbarActionLink" value="/staff/scan"/>
<!DOCTYPE html>
<html lang="en">
<%@ include file="/WEB-INF/views/includes/head.jspf" %>
<body>
<div class="app-shell">
  <%@ include file="/WEB-INF/views/includes/staff-sidebar.jspf" %>
  <div class="main">
    <%@ include file="/WEB-INF/views/includes/topbar.jspf" %>
    <div class="content">
      <%@ include file="/WEB-INF/views/includes/flash.jspf" %>
      <div class="grid grid-3 mb-2">
        <div class="stat-card"><div class="label">Arrived parcels</div><div class="value">${counts.Arrived}</div><div class="sub">Waiting to be stored or marked Ready</div></div>
        <div class="stat-card"><div class="label">Ready for collection</div><div class="value accent">${counts.Ready}</div><div class="sub">Available for student QR selection</div></div>
        <div class="stat-card"><div class="label">Collected</div><div class="value">${counts.Collected}</div><div class="sub">Verified by QR scan</div></div>
      </div>

      <div class="grid grid-main-side">
        <div class="card">
          <div class="card-pad" style="padding-bottom:0;">
            <div class="card-head">
              <div><h2 class="card-title">Recent parcels</h2><div class="card-sub">Latest arrivals across all students</div></div>
              <a class="small" href="${ctx}/staff/parcels/new">Register parcel</a>
            </div>
          </div>
          <div class="table-wrap">
            <table class="table">
              <thead><tr><th>Tracking</th><th>Student</th><th>Location</th><th>Status</th><th>Action</th></tr></thead>
              <tbody>
              <c:choose>
                <c:when test="${empty recent}"><tr><td colspan="5" class="empty-state">No parcels registered yet.</td></tr></c:when>
                <c:otherwise>
                  <c:forEach var="p" items="${recent}">
                    <tr>
                      <td><span class="strong"><c:out value="${p.TrackingNo}"/></span><div class="tiny muted"><c:out value="${p.Courier}"/></div></td>
                      <td><c:out value="${p.StudentName}"/></td>
                      <td class="muted"><c:out value="${p.LocationText}"/></td>
                      <td><span class="status status-${p.ParcelStatus == 'READY' ? 'ready' : (p.ParcelStatus == 'COLLECTED' ? 'collected' : 'arrived')}"><c:out value="${p.StatusLabel}"/></span></td>
                      <td>
                        <c:choose>
                          <c:when test="${p.ParcelStatus == 'ARRIVED' && not empty p.LocationID}">
                            <form class="inline-form" method="post" action="${ctx}/staff/parcels/status">
                              <input type="hidden" name="parcelId" value="${p.ParcelID}">
                              <input type="hidden" name="action" value="ready">
                              <button class="btn btn-sm" type="submit">Mark Ready</button>
                            </form>
                          </c:when>
                          <c:when test="${p.ParcelStatus == 'ARRIVED'}"><span class="tiny muted">Assign location first</span></c:when>
                          <c:otherwise><span class="tiny muted">-</span></c:otherwise>
                        </c:choose>
                      </td>
                    </tr>
                  </c:forEach>
                </c:otherwise>
              </c:choose>
              </tbody>
            </table>
          </div>
        </div>

        <div class="card card-pad">
          <h2 class="card-title mb-2">Quick actions</h2>
          <div class="quick-actions">
            <a class="btn" href="${ctx}/staff/parcels/new">Register Parcel</a>
            <a class="btn btn-secondary" href="${ctx}/staff/scan">Scan QR Code</a>
            <a class="btn btn-secondary" href="${ctx}/staff/lookup">Find Parcel Location</a>
          </div>
          <div class="divider"></div>
          <h3 class="card-title mb-1">Counter reminder</h3>
          <p class="small muted" style="line-height:1.6;">Check the student ID card before confirming every QR collection. A new parcel needs a storage location from Management before it can be marked Ready.</p>
          <div class="info-box mt-2">
            <strong>Announcements</strong><br>
            <c:choose>
              <c:when test="${empty announcements}">No staff announcements right now.</c:when>
              <c:otherwise>
                <c:forEach var="n" items="${announcements}" begin="0" end="0"><c:out value="${n.Title}"/></c:forEach>
                <div class="mt-1"><a href="${ctx}/notices">View all announcements</a></div>
              </c:otherwise>
            </c:choose>
          </div>
        </div>
      </div>
    </div>
  </div>
</div>
<script src="${ctx}/assets/js/app.js"></script>
</body>
</html>
