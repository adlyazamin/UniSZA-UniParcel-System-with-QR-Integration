<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="My Parcels"/>
<c:set var="activeTab" value="parcels"/>
<!DOCTYPE html>
<html lang="en">
<%@ include file="/WEB-INF/views/includes/head.jspf" %>
<body class="student-body">
<div class="phone-shell">
  <div class="accent-strip"></div>
  <%@ include file="/WEB-INF/views/includes/student-header.jspf" %>
  <main class="mobile-content">
    <div class="mobile-title">Hello, <c:out value="${sessionScope.user.firstName}"/></div>
    <div class="mobile-sub">Student Dashboard</div>
    <%@ include file="/WEB-INF/views/includes/flash.jspf" %>

    <c:forEach var="n" items="${announcements}" begin="0" end="0">
      <div class="notice-banner">
        <div class="label">Campus notice</div>
        <div class="text"><c:out value="${n.Title}"/></div>
      </div>
    </c:forEach>

    <div class="section-title">Quick actions</div>
    <div class="quick-grid">
      <a class="quick-card" href="#parcels"><div class="q-title">My Parcels</div><div class="q-sub">${readyCount} ready for collection</div></a>
      <a class="quick-card accent" href="${ctx}${activeQr ? '/student/qr' : '/student/select'}"><div class="q-title">Collection QR</div><div class="q-sub">${activeQr ? 'View active QR' : 'Select and generate'}</div></a>
    </div>

    <div id="parcels" class="flex-between" style="margin-bottom:8px;">
      <div class="section-title" style="margin:0;">My Parcels (${totalCount})</div>
      <span class="small muted">${readyCount} ready</span>
    </div>
    <div class="filter-pills">
      <span class="pill active">All</span>
      <span class="pill">Ready</span>
      <span class="pill">Collected</span>
    </div>

    <c:choose>
      <c:when test="${empty parcels}">
        <div class="card card-pad empty-state">No parcels have been registered for your account yet.</div>
      </c:when>
      <c:otherwise>
        <c:forEach var="p" items="${parcels}">
          <div class="parcel-card ${p.ParcelStatus == 'READY' ? 'ready' : ''}">
            <div class="row">
              <div class="tracking"><c:out value="${p.TrackingNo}"/></div>
              <span class="status status-${p.ParcelStatus == 'READY' ? 'ready' : (p.ParcelStatus == 'COLLECTED' ? 'collected' : 'arrived')}"><c:out value="${p.StatusLabel}"/></span>
            </div>
            <div class="meta"><c:out value="${p.Courier}"/> &nbsp;|&nbsp; <c:out value="${p.LocationText}"/></div>
            <c:choose>
              <c:when test="${p.ParcelStatus == 'READY'}">
                <div class="actions">
                  <a class="btn btn-sm" href="${ctx}/student/select?pick=${p.ParcelID}">Add to QR</a>
                  <span class="tiny muted">Select for QR collection</span>
                </div>
              </c:when>
              <c:when test="${p.ParcelStatus == 'COLLECTED'}">
                <div class="tiny muted" style="margin-top:10px;">Collected on <c:out value="${p.CollectedAtText}"/></div>
              </c:when>
              <c:otherwise>
                <div class="tiny muted" style="margin-top:10px;">Arrived <c:out value="${p.ArrivalDateText}"/>. UniParcel staff are preparing it for collection.</div>
              </c:otherwise>
            </c:choose>
          </div>
        </c:forEach>
      </c:otherwise>
    </c:choose>
  </main>
  <%@ include file="/WEB-INF/views/includes/student-nav.jspf" %>
</div>
<script src="${ctx}/assets/js/app.js"></script>
</body>
</html>
