<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="Register Parcel"/>
<c:set var="pageSubtitle" value="Record an incoming parcel at the counter"/>
<c:set var="activeMenu" value="register"/>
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
        <div class="card card-pad">
          <h2 class="card-title">New incoming parcel</h2>
          <p class="small muted mb-2">The parcel starts with status <strong>Arrived</strong>. After Management assigns a storage location, you can mark it Ready for collection.</p>
          <form method="post" action="${ctx}/staff/parcels/new">
            <div class="form-grid">
              <div class="form-group">
                <label for="trackingNo">Tracking number</label>
                <input type="text" id="trackingNo" name="trackingNo" value="<c:out value='${trackingNo}'/>" placeholder="Example: UP-2401-1234" required>
              </div>
              <div class="form-group">
                <label for="courier">Courier</label>
                <select id="courier" name="courier" required>
                  <option value="">Select courier</option>
                  <c:forEach var="c" items="${['J&T Express','PosLaju','Ninja Van','DHL eCommerce','City-Link Express','Other']}">
                    <option value="${c}" ${courier == c ? 'selected' : ''}>${c}</option>
                  </c:forEach>
                </select>
              </div>
              <div class="form-group">
                <label for="studentId">Student</label>
                <select id="studentId" name="studentId" required>
                  <option value="">Select student</option>
                  <c:forEach var="s" items="${students}">
                    <option value="${s.StudentID}" ${studentId == s.StudentID ? 'selected' : ''}><c:out value="${s.Name}"/> - <c:out value="${s.Programme}"/></option>
                  </c:forEach>
                </select>
              </div>
              <div class="form-group">
                <label for="arrivalDate">Arrival date</label>
                <input type="date" id="arrivalDate" name="arrivalDate" value="<c:out value='${arrivalDate}'/>" required>
              </div>
            </div>
            <div class="form-actions">
              <button type="submit" class="btn">Save Parcel</button>
              <a class="btn btn-secondary" href="${ctx}/staff/dashboard">Cancel</a>
            </div>
          </form>
        </div>
      </div>
    </div>
  </div>
</div>
<script src="${ctx}/assets/js/app.js"></script>
</body>
</html>
