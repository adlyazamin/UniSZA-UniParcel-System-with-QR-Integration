<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="Parcel Inventory"/>
<c:set var="pageSubtitle" value="Storage locations and parcel placement"/>
<c:set var="activeMenu" value="inventory"/>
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
      <div class="grid grid-3 mb-2">
        <div class="stat-card"><div class="label">Storage zones</div><div class="value">${stats.Zones}</div><div class="sub">${stats.Locations} storage locations</div></div>
        <div class="stat-card"><div class="label">Total capacity</div><div class="value">${stats.Capacity}</div><div class="sub">Slots across all locations</div></div>
        <div class="stat-card"><div class="label">Unassigned parcels</div><div class="value accent">${parcelCounts.Unassigned}</div><div class="sub">Need a storage location</div></div>
      </div>

      <div class="grid grid-side-main mb-2">
        <div class="card card-pad">
          <h2 class="card-title" id="locationFormTitle">Add storage location</h2>
          <form method="post" action="${ctx}/management/inventory">
            <input type="hidden" name="action" value="saveLocation">
            <input type="hidden" name="locationId" id="locationId" value="${not empty editLocation ? editLocation.LocationID : 0}">
            <div class="form-group"><label for="locationCode">Location code</label><input type="text" id="locationCode" name="locationCode" value="<c:out value='${editLocation.LocationCode}'/>" placeholder="Example: LOC-D2" required></div>
            <div class="form-grid">
              <div class="form-group"><label for="zone">Zone</label><input type="text" id="zone" name="zone" value="<c:out value='${editLocation.Zone}'/>" placeholder="Zone D" required></div>
              <div class="form-group"><label for="shelf">Shelf / rack</label><input type="text" id="shelf" name="shelf" value="<c:out value='${editLocation.Shelf}'/>" placeholder="Shelf 2" required></div>
            </div>
            <div class="form-group"><label for="capacity">Capacity</label><input type="number" id="capacity" name="capacity" min="1" value="${not empty editLocation ? editLocation.Capacity : 20}" required></div>
            <div class="form-group"><label for="notes">Notes</label><input type="text" id="notes" name="notes" value="<c:out value='${editLocation.Notes}'/>" placeholder="Optional"></div>
            <div class="form-actions">
              <button type="submit" class="btn">${not empty editLocation ? 'Update Location' : 'Save Location'}</button>
              <c:if test="${not empty editLocation}"><a class="btn btn-secondary" href="${ctx}/management/inventory">Cancel</a></c:if>
            </div>
          </form>
        </div>

        <div class="card">
          <div class="card-pad" style="padding-bottom:0;"><div class="card-head"><div><h2 class="card-title">Storage locations</h2><div class="card-sub">Parcels currently stored by location</div></div></div></div>
          <div class="table-wrap">
            <table class="table">
              <thead><tr><th>Code</th><th>Zone</th><th>Shelf / rack</th><th>Capacity</th><th>Parcels</th><th>Usage</th><th>Status</th><th>Action</th></tr></thead>
              <tbody>
              <c:forEach var="l" items="${locations}">
                <tr>
                  <td class="strong"><c:out value="${l.LocationCode}"/></td>
                  <td><c:out value="${l.Zone}"/></td>
                  <td><c:out value="${l.Shelf}"/></td>
                  <td>${l.Capacity}</td>
                  <td>${l.Occupied}</td>
                  <td style="min-width:110px;"><div class="progress"><div class="progress-bar ${l.UsagePct >= 85 ? 'high' : ''}" style="width:${l.UsagePct}%;"></div></div><span class="tiny muted">${l.UsagePct}%</span></td>
                  <td><span class="status status-${l.StatusLabel == 'Available' ? 'available' : 'almost-full'}">${l.StatusLabel}</span></td>
                  <td><a class="btn btn-sm btn-secondary" href="${ctx}/management/inventory?edit=${l.LocationID}">Edit</a></td>
                </tr>
              </c:forEach>
              </tbody>
            </table>
          </div>
        </div>
      </div>

      <div class="grid grid-side-main">
        <div class="card card-pad">
          <h2 class="card-title">Assign parcel to storage location</h2>
          <p class="small muted">Choose an active parcel, then pick a location with free capacity. After this, Staff can mark an Arrived parcel Ready.</p>
          <form method="post" action="${ctx}/management/inventory">
            <input type="hidden" name="action" value="assignParcel">
            <div class="form-group">
              <label for="parcelId">Parcel</label>
              <select id="parcelId" name="parcelId" required>
                <option value="">Select parcel</option>
                <c:forEach var="p" items="${parcels}">
                  <option value="${p.ParcelID}"><c:out value="${p.TrackingNo}"/> - <c:out value="${p.StudentName}"/> (${p.ParcelStatus}) - <c:out value="${p.LocationText}"/></option>
                </c:forEach>
              </select>
            </div>
            <div class="form-group">
              <label for="assignLocation">Storage location</label>
              <select id="assignLocation" name="locationId" required>
                <option value="">Select location</option>
                <c:forEach var="l" items="${locations}">
                  <option value="${l.LocationID}"><c:out value="${l.LocationCode}"/> - <c:out value="${l.Zone}"/>, <c:out value="${l.Shelf}"/> (${l.Occupied}/${l.Capacity})</option>
                </c:forEach>
              </select>
            </div>
            <button type="submit" class="btn btn-block">Assign Parcel</button>
          </form>
        </div>

        <div class="card">
          <div class="card-pad" style="padding-bottom:0;"><div class="card-head"><div><h2 class="card-title">Active parcels and locations</h2><div class="card-sub">Parcels that are not yet collected</div></div></div></div>
          <div class="table-wrap">
            <table class="table">
              <thead><tr><th>Tracking</th><th>Student</th><th>Status</th><th>Current location</th></tr></thead>
              <tbody>
              <c:forEach var="p" items="${parcels}">
                <tr>
                  <td class="strong"><c:out value="${p.TrackingNo}"/></td>
                  <td><c:out value="${p.StudentName}"/></td>
                  <td><span class="status status-${p.ParcelStatus == 'READY' ? 'ready' : 'arrived'}">${p.ParcelStatus == 'READY' ? 'Ready' : 'Arrived'}</span></td>
                  <td class="muted"><c:out value="${p.LocationText}"/></td>
                </tr>
              </c:forEach>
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
