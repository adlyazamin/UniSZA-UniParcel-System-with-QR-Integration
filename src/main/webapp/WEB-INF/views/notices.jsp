<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="Announcements"/>
<c:set var="pageSubtitle" value="Updates for your role"/>
<c:set var="activeMenu" value="notices"/>
<c:set var="activeTab" value="notices"/>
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
    <div class="mobile-title">Notices</div>
    <div class="mobile-sub">Announcements from UniParcel management</div>
    <%@ include file="/WEB-INF/views/includes/flash.jspf" %>
    <c:choose>
      <c:when test="${empty notices}"><div class="card card-pad empty-state">No announcements have been published yet.</div></c:when>
      <c:otherwise>
        <c:forEach var="n" items="${notices}">
          <div class="card card-pad mb-2">
            <div class="flex-between"><span class="audience-badge"><c:out value="${n.Audience}"/></span><span class="tiny muted"><c:out value="${n.PostedAtText}"/></span></div>
            <h3 style="font-size:14px;margin:10px 0 4px;"><c:out value="${n.Title}"/></h3>
            <p class="small muted" style="margin:0;line-height:1.6;"><c:out value="${n.Content}"/></p>
            <div class="tiny muted" style="margin-top:8px;">Posted by <c:out value="${n.PostedBy}"/></div>
          </div>
        </c:forEach>
      </c:otherwise>
    </c:choose>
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
      <%@ include file="/WEB-INF/views/includes/flash.jspf" %>
      <div style="max-width:860px;">
        <c:choose>
          <c:when test="${empty notices}"><div class="card card-pad empty-state">No announcements have been published for your role yet.</div></c:when>
          <c:otherwise>
            <c:forEach var="n" items="${notices}">
              <div class="card card-pad mb-2">
                <div class="flex-between"><span class="audience-badge"><c:out value="${n.Audience}"/></span><span class="tiny muted"><c:out value="${n.PostedAtText}"/></span></div>
                <h3 style="font-size:15px;margin:10px 0 5px;"><c:out value="${n.Title}"/></h3>
                <p class="small muted" style="margin:0;line-height:1.65;"><c:out value="${n.Content}"/></p>
                <div class="tiny muted" style="margin-top:8px;">Posted by <c:out value="${n.PostedBy}"/></div>
              </div>
            </c:forEach>
          </c:otherwise>
        </c:choose>
      </div>
    </div>
  </div>
</div>
</body>
</c:otherwise>
</c:choose>
<script src="${ctx}/assets/js/app.js"></script>
</html>
