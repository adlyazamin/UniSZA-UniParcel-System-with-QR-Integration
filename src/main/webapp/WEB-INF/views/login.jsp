<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="Login"/>
<!DOCTYPE html>
<html lang="en">
<%@ include file="/WEB-INF/views/includes/head.jspf" %>
<body class="auth-page">
<div class="auth-top-strip"></div>
<div class="auth-wrap">
  <div class="auth-header">
    <span class="brand"><span class="logo-mark">UP</span><span>UniParcel</span></span>
    <span class="campus">UniSZA</span>
  </div>
  <%@ include file="/WEB-INF/views/includes/flash.jspf" %>
  <div class="login-card">
    <div class="avatar-mark">UP</div>
    <h1>Welcome to UniParcel</h1>
    <p class="subtitle">Sign in to manage parcels, QR collection and daily operations.</p>
    <form method="post" action="${ctx}/login" autocomplete="off">
      <div class="form-group">
        <label for="username">Username</label>
        <input type="text" id="username" name="username" value="<c:out value='${not empty username ? username : param.username}'/>" placeholder="Enter your username" required autofocus>
      </div>
      <div class="form-group">
        <label for="password">Password</label>
        <input type="password" id="password" name="password" placeholder="Enter your password" required>
      </div>
      <div class="flex-between" style="margin:4px 0 14px;">
        <span class="small muted">Accounts are created by UniParcel management.</span>
      </div>
      <button type="submit" class="btn btn-block">Sign In</button>
    </form>
    <div class="role-chips">
      <span class="chip">Student</span><span class="chip">Staff</span><span class="chip">Management</span>
    </div>
    <div class="demo-box">
      <strong>Demo accounts</strong>
      <div class="demo-grid">
        <span>Student: student1 / student123</span>
        <span>Staff: staff1 / staff123</span>
        <span>Student: student2 / student123</span>
        <span>Management: manager1 / manager123</span>
      </div>
    </div>
  </div>
  <div class="auth-footer">UniParcel System with QR Integration<br>Final Year Project Prototype</div>
</div>
</body>
</html>
