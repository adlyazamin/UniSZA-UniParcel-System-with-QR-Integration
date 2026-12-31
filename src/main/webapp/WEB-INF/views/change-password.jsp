<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="Change Password"/>
<c:set var="activeMenu" value=""/>
<c:set var="activeTab" value="profile"/>
<!DOCTYPE html>
<html lang="en">
<%@ include file="/WEB-INF/views/includes/head.jspf" %>
<c:choose>
<c:when test="${sessionScope.user.student}">
<body class="student-body">
<div class="phone-shell">
  <div class="accent-strip"></div>
  <%@ include file="/WEB-INF/views/includes/student-header.jspf" %>
  <main class="mobile-content">
    <div class="mobile-title">Profile</div>
    <div class="mobile-sub">Signed in as <c:out value="${sessionScope.user.displayName}"/> (${sessionScope.user.roleLabel})</div>
    <%@ include file="/WEB-INF/views/includes/flash.jspf" %>
    <div class="card card-pad">
      <h2 class="card-title mb-2">Change password</h2>
      <form method="post" action="${ctx}/account/password">
        <div class="form-group"><label for="currentPassword">Current password</label><input type="password" id="currentPassword" name="currentPassword" required></div>
        <div class="form-group"><label for="newPassword">New password</label><input type="password" id="newPassword" name="newPassword" minlength="8" required><div class="help">At least 8 characters.</div></div>
        <div class="form-group"><label for="confirmPassword">Confirm new password</label><input type="password" id="confirmPassword" name="confirmPassword" minlength="8" required></div>
        <button type="submit" class="btn btn-block">Update password</button>
      </form>
      <div class="divider"></div>
      <a class="btn btn-secondary btn-block" href="${ctx}/logout">Log out</a>
    </div>
  </main>
  <%@ include file="/WEB-INF/views/includes/student-nav.jspf" %>
</div>
</body>
</c:when>
<c:otherwise>
<body>
<div class="app-shell">
  <c:choose>
    <c:when test="${sessionScope.user.staff}"><%@ include file="/WEB-INF/views/includes/staff-sidebar.jspf" %></c:when>
    <c:otherwise><%@ include file="/WEB-INF/views/includes/management-sidebar.jspf" %></c:otherwise>
  </c:choose>
  <div class="main">
    <%@ include file="/WEB-INF/views/includes/topbar.jspf" %>
    <div class="content">
      <div style="max-width:560px;">
        <%@ include file="/WEB-INF/views/includes/flash.jspf" %>
        <div class="card card-pad">
          <h2 class="card-title mb-2">Change password</h2>
          <p class="small muted">Signed in as <c:out value="${sessionScope.user.displayName}"/> (${sessionScope.user.roleLabel}).</p>
          <form method="post" action="${ctx}/account/password">
            <div class="form-group"><label for="currentPassword">Current password</label><input type="password" id="currentPassword" name="currentPassword" required></div>
            <div class="form-group"><label for="newPassword">New password</label><input type="password" id="newPassword" name="newPassword" minlength="8" required><div class="help">At least 8 characters.</div></div>
            <div class="form-group"><label for="confirmPassword">Confirm new password</label><input type="password" id="confirmPassword" name="confirmPassword" minlength="8" required></div>
            <div class="form-actions"><button type="submit" class="btn">Update password</button><a class="btn btn-secondary" href="${ctx}${sessionScope.user.dashboardPath}">Back to dashboard</a></div>
          </form>
        </div>
      </div>
    </div>
  </div>
</div>
</body>
</c:otherwise>
</c:choose>
<script src="${ctx}/assets/js/app.js"></script>
</html>
