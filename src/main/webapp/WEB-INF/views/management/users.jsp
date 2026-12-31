<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="User Accounts"/>
<c:set var="pageSubtitle" value="Create accounts and control access"/>
<c:set var="activeMenu" value="users"/>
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
      <div class="grid grid-side-main">
        <div class="card card-pad">
          <h2 class="card-title">Create user account</h2>
          <p class="small muted">Student accounts get a student profile; staff and management accounts get a position.</p>
          <form method="post" action="${ctx}/management/users">
            <input type="hidden" name="action" value="create">
            <div class="form-group"><label for="username">Username</label><input type="text" id="username" name="username" placeholder="Example: student5" required></div>
            <div class="form-group"><label for="password">Temporary password</label><input type="password" id="password" name="password" minlength="8" required><div class="help">At least 8 characters. The user can change it later.</div></div>
            <div class="form-group"><label for="userRole">Role</label>
              <select id="userRole" name="role" required>
                <option value="STUDENT">Student</option>
                <option value="STAFF">Staff</option>
                <option value="MANAGEMENT">Management</option>
              </select>
            </div>
            <div class="form-group"><label for="name">Full name</label><input type="text" id="name" name="name" required></div>
            <div class="form-group"><label for="email">Email</label><input type="email" id="email" name="email" required></div>
            <div class="form-group"><label for="phone">Phone</label><input type="text" id="phone" name="phone" placeholder="Optional"></div>
            <div class="form-group" id="programmeGroup"><label for="programme">Programme</label><input type="text" id="programme" name="programme" placeholder="Example: Bachelor of Computer Science"></div>
            <div class="form-group hidden" id="positionGroup"><label for="position">Position</label><input type="text" id="position" name="position" placeholder="Example: Counter Staff"></div>
            <button type="submit" class="btn btn-block">Create Account</button>
          </form>
        </div>

        <div class="card">
          <div class="card-pad" style="padding-bottom:0;"><div class="card-head"><div><h2 class="card-title">All user accounts (${users.size()})</h2><div class="card-sub">Disable an account to block sign in without deleting its records</div></div></div></div>
          <div class="table-wrap">
            <table class="table">
              <thead><tr><th>Username</th><th>Name</th><th>Role</th><th>Email</th><th>Status</th><th>Action</th></tr></thead>
              <tbody>
              <c:forEach var="u" items="${users}">
                <tr>
                  <td class="strong"><c:out value="${u.Username}"/></td>
                  <td><c:out value="${u.DisplayName}"/></td>
                  <td><span class="audience-badge">${u.Role}</span></td>
                  <td class="muted"><c:out value="${u.Email}"/></td>
                  <td><span class="status status-${u.AccountStatus == 'ACTIVE' ? 'active' : 'disabled'}">${u.AccountStatus}</span></td>
                  <td>
                    <c:choose>
                      <c:when test="${u.UserID == sessionScope.user.userId}">
                        <span class="tiny muted">Current account</span>
                      </c:when>
                      <c:otherwise>
                        <form class="inline-form" method="post" action="${ctx}/management/users">
                          <input type="hidden" name="action" value="status">
                          <input type="hidden" name="userId" value="${u.UserID}">
                          <input type="hidden" name="status" value="${u.AccountStatus == 'ACTIVE' ? 'DISABLED' : 'ACTIVE'}">
                          <button type="submit" class="btn btn-sm ${u.AccountStatus == 'ACTIVE' ? 'btn-secondary' : ''}">${u.AccountStatus == 'ACTIVE' ? 'Disable' : 'Enable'}</button>
                        </form>
                      </c:otherwise>
                    </c:choose>
                  </td>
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
