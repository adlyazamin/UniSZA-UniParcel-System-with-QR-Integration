<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="Collection QR"/>
<c:set var="activeTab" value="qr"/>
<!DOCTYPE html>
<html lang="en">
<%@ include file="/WEB-INF/views/includes/head.jspf" %>
<body class="student-body">
<div class="phone-shell">
  <div class="accent-strip"></div>
  <div class="back-header">
    <a class="back-btn" href="${ctx}/student/dashboard">&lt;</a>
    <h1>Collection QR</h1>
    <span class="status status-active">Active</span>
  </div>
  <main class="mobile-content">
    <%@ include file="/WEB-INF/views/includes/flash.jspf" %>
    <div class="qr-card">
      <span class="status status-active">Waiting for staff scan</span>
      <div class="instruction">Show this QR code to UniParcel staff to collect your parcels.</div>
      <img class="qr-image" src="${ctx}/qr-image?token=${tx.QRCodeValue}" alt="Collection QR code">
      <div class="qr-reference"><c:out value="${tx.QRCodeValue}"/></div>
      <div class="tiny muted" style="margin-top:3px;">Generated <c:out value="${tx.CreatedAtText}"/></div>
      <div class="divider"></div>
      <div style="text-align:left;">
        <div class="small bold mb-1">Included parcels (${items.size()})</div>
        <c:forEach var="item" items="${items}">
          <div class="qr-item">
            <span class="t"><c:out value="${item.TrackingNo}"/></span>
            <span class="tiny muted"><c:out value="${item.LocationText}"/></span>
          </div>
        </c:forEach>
      </div>
    </div>
    <div class="qr-note">
      <strong>Bring your student ID card.</strong><br>
      Staff will verify your identity and the parcels before releasing them. This QR code expires when collection is completed or when you generate a new one.
    </div>
    <a class="btn btn-block mt-2" href="${ctx}/student/dashboard">Done</a>
    <a class="btn btn-secondary btn-block mt-1" href="${ctx}/student/select">Change selected parcels</a>
    <div class="text-center tiny muted mt-2">QR expires when collection is completed</div>
  </main>
  <%@ include file="/WEB-INF/views/includes/student-nav.jspf" %>
</div>
<script src="${ctx}/assets/js/app.js"></script>
</body>
</html>
