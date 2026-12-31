<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="Announcements"/>
<c:set var="pageSubtitle" value="Post updates for students and staff"/>
<c:set var="activeMenu" value="announcements"/>
<c:set var="fTitle" value="${empty editAnnouncement ? '' : editAnnouncement.Title}"/>
<c:set var="fContent" value="${empty editAnnouncement ? '' : editAnnouncement.Content}"/>
<c:set var="fAudience" value="${empty editAnnouncement ? 'ALL' : editAnnouncement.Audience}"/>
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
          <h2 class="card-title">${empty editAnnouncement ? 'Create announcement' : 'Edit announcement'}</h2>
          <p class="small muted">Published announcements appear on the dashboard of the selected audience.</p>
          <form method="post" action="${ctx}/management/announcements">
            <input type="hidden" name="action" value="save">
            <input type="hidden" name="announcementId" value="${empty editAnnouncement ? 0 : editAnnouncement.AnnouncementID}">
            <div class="form-group">
              <label for="annTitle">Title</label>
              <input type="text" id="annTitle" name="title" value="${fTitle}" placeholder="Example: UniParcel closes at 4:30 PM on Friday" required>
            </div>
            <div class="form-group">
              <label for="audience">Audience</label>
              <select id="audience" name="audience" required>
                <option value="ALL" ${fAudience == 'ALL' ? 'selected' : ''}>All users</option>
                <option value="STUDENTS" ${fAudience == 'STUDENTS' ? 'selected' : ''}>Students</option>
                <option value="STAFF" ${fAudience == 'STAFF' ? 'selected' : ''}>Staff</option>
              </select>
            </div>
            <div class="form-group">
              <label for="annContent">Message</label>
              <textarea id="annContent" name="content" required style="min-height:140px;" placeholder="Write a clear message with the date, time and any action needed.">${fContent}</textarea>
            </div>
            <div class="form-actions">
              <button type="submit" class="btn" name="status" value="PUBLISHED">Publish Announcement</button>
              <button type="submit" class="btn btn-secondary" name="status" value="DRAFT">Save as Draft</button>
            </div>
            <c:if test="${not empty editAnnouncement}">
              <div class="mt-2"><a class="btn btn-secondary btn-block" href="${ctx}/management/announcements">Cancel edit</a></div>
            </c:if>
          </form>
        </div>

        <div class="card card-pad">
          <div class="card-head"><div><h2 class="card-title">Announcement history (${announcements.size()})</h2><div class="card-sub">Published, draft and archived notices</div></div></div>
          <c:choose>
            <c:when test="${empty announcements}"><div class="empty-state">No announcements yet. Publish the first one using the form.</div></c:when>
            <c:otherwise>
              <c:forEach var="a" items="${announcements}">
                <div class="announcement-item">
                  <div class="flex-between">
                    <span class="audience-badge"><c:out value="${a.AudienceLabel}"/></span>
                    <span class="status status-${a.Status == 'PUBLISHED' ? 'published' : (a.Status == 'DRAFT' ? 'draft' : 'archived')}">${a.Status}</span>
                  </div>
                  <h4 style="margin-top:8px;"><c:out value="${a.Title}"/></h4>
                  <div class="meta"><c:out value="${a.PostedAtText}"/> &middot; by <c:out value="${a.PostedBy}"/></div>
                  <p><c:out value="${a.Content}"/></p>
                  <div class="flex">
                    <a class="link-btn" href="${ctx}/management/announcements?edit=${a.AnnouncementID}">Edit</a>
                    <c:if test="${a.Status != 'ARCHIVED'}">
                      <form class="inline-form" method="post" action="${ctx}/management/announcements" onsubmit="return confirm('Archive this announcement?');">
                        <input type="hidden" name="action" value="archive">
                        <input type="hidden" name="announcementId" value="${a.AnnouncementID}">
                        <button type="submit" class="link-btn link-muted">Archive</button>
                      </form>
                    </c:if>
                  </div>
                </div>
              </c:forEach>
            </c:otherwise>
          </c:choose>
        </div>
      </div>
    </div>
  </div>
</div>
<script src="${ctx}/assets/js/app.js"></script>
</body>
</html>
