<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="Select Parcels"/>
<c:set var="activeTab" value="qr"/>
<!DOCTYPE html>
<html lang="en">
<%@ include file="/WEB-INF/views/includes/head.jspf" %>
<body class="student-body">
<div class="phone-shell">
  <div class="accent-strip"></div>
  <div class="back-header">
    <a class="back-btn" href="${ctx}/student/dashboard">&lt;</a>
    <h1>Select Parcels</h1>
    <span class="small muted">QR</span>
  </div>
  <main class="mobile-content">
    <%@ include file="/WEB-INF/views/includes/flash.jspf" %>
    <p class="small muted">Choose the parcels you want to collect. One QR code will be created for all selected parcels.</p>

    <c:choose>
      <c:when test="${empty readyParcels}">
        <div class="card card-pad empty-state">
          <div class="big">No ready parcels</div>
          You do not have any parcels with status Ready for collection right now.
          <div class="mt-2"><a class="btn btn-secondary btn-sm" href="${ctx}/student/dashboard">Back to My Parcels</a></div>
        </div>
      </c:when>
      <c:otherwise>
        <form method="post" action="${ctx}/student/select" id="selectForm">
          <div class="section-title">Ready for collection (${readyParcels.size()})</div>
          <c:forEach var="p" items="${readyParcels}">
            <div class="select-card ${param.pick == p.ParcelID ? 'checked' : ''}">
              <input type="checkbox" name="parcelIds" value="${p.ParcelID}" id="parcel${p.ParcelID}" ${param.pick == p.ParcelID ? 'checked' : ''}>
              <label for="parcel${p.ParcelID}">
                <div class="tracking"><c:out value="${p.TrackingNo}"/></div>
                <div class="meta"><c:out value="${p.Courier}"/></div>
                <div class="location">Location: <c:out value="${p.LocationText}"/></div>
                <div class="tiny muted">Arrived <c:out value="${p.ArrivalDateText}"/></div>
              </label>
            </div>
          </c:forEach>
          <div class="info-box">
            <strong>How it works</strong><br>
            Show the generated QR code to UniParcel staff. Staff will scan it and confirm the handover in person. Bring your student ID card.
          </div>
          <div class="fixed-footer" style="margin:18px -18px -24px;">
            <div style="font-size:13px;font-weight:700;"><span id="selectedCount">0 parcels selected</span></div>
            <div class="small muted" style="margin:2px 0 10px;">Collection QR will include all selected parcels.</div>
            <button type="submit" class="btn btn-block" id="generateQrBtn" disabled>Generate Collection QR</button>
          </div>
        </form>
      </c:otherwise>
    </c:choose>
  </main>
  <%@ include file="/WEB-INF/views/includes/student-nav.jspf" %>
</div>
<script src="${ctx}/assets/js/app.js"></script>
</body>
</html>
