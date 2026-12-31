<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="Location Lookup"/>
<c:set var="pageSubtitle" value="Find where a parcel is stored"/>
<c:set var="activeMenu" value="lookup"/>
<!DOCTYPE html>
<html lang="en">
<%@ include file="/WEB-INF/views/includes/head.jspf" %>
<body>
<div class="app-shell">
  <%@ include file="/WEB-INF/views/includes/staff-sidebar.jspf" %>
  <div class="main">
    <%@ include file="/WEB-INF/views/includes/topbar.jspf" %>
    <div class="content">
      <div style="max-width:760px;">
        <%@ include file="/WEB-INF/views/includes/flash.jspf" %>
        <div class="card card-pad mb-2">
          <h2 class="card-title mb-2">Look up parcel location</h2>
          <form method="get" action="${ctx}/staff/lookup" class="search-row">
            <div class="form-group">
              <label for="tracking">Tracking number</label>
              <input type="text" id="tracking" name="tracking" value="<c:out value='${tracking}'/>" placeholder="Example: UP-2401-0891" required autofocus>
            </div>
            <button type="submit" class="btn">Find Location</button>
          </form>
          <div class="help mt-1">Try <strong>UP-2401-0891</strong> or <strong>UP-2401-1002</strong> with the demo data.</div>
        </div>

        <c:if test="${not empty parcel}">
          <div class="card card-pad">
            <div class="flex-between">
              <div><div class="card-title"><c:out value="${parcel.TrackingNo}"/></div><div class="card-sub"><c:out value="${parcel.Courier}"/> &middot; Arrived <c:out value="${parcel.ArrivalDateText}"/></div></div>
              <span class="status status-${parcel.ParcelStatus == 'READY' ? 'ready' : (parcel.ParcelStatus == 'COLLECTED' ? 'collected' : 'arrived')}">${parcel.ParcelStatus}</span>
            </div>
            <div class="divider"></div>
            <div class="grid grid-2">
              <div class="soft-box"><div class="tiny muted">Student</div><div class="bold"><c:out value="${parcel.StudentName}"/></div></div>
              <div class="soft-box"><div class="tiny muted">Storage location</div><div class="bold"><c:out value="${parcel.LocationText}"/></div><c:if test="${not empty parcel.LocationCode}"><div class="tiny muted">${parcel.LocationCode}</div></c:if></div>
            </div>
            <c:if test="${parcel.ParcelStatus == 'COLLECTED'}">
              <div class="info-box mt-2">This parcel was collected on <c:out value="${parcel.CollectedAtText}"/>.</div>
            </c:if>
            <c:if test="${parcel.LocationText == 'Not assigned' && parcel.ParcelStatus != 'COLLECTED'}">
              <div class="warn-box mt-2">This parcel has not been assigned to a storage location yet. Ask Management to assign it in Parcel Inventory.</div>
            </c:if>
          </div>
        </c:if>
      </div>
    </div>
  </div>
</div>
<script src="${ctx}/assets/js/app.js"></script>
</body>
</html>
