<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="Salary Details"/>
<c:set var="pageSubtitle" value="Base salary, overtime rate and allowance"/>
<c:set var="activeMenu" value="payroll"/>
<c:set var="fStaff" value="${empty editRow ? '' : editRow.StaffID}"/>
<c:set var="fBase" value="${empty editRow ? '' : editRow.BaseSalary}"/>
<c:set var="fRate" value="${empty editRow ? '' : editRow.OvertimeRate}"/>
<c:set var="fAllow" value="${empty editRow ? '' : editRow.Allowance}"/>
<c:set var="fDate" value="${empty editRow ? effectiveDate : editRow.EffectiveDateText}"/>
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
          <h2 class="card-title">${empty editRow ? 'Add salary details' : 'Update salary details'}</h2>
          <c:if test="${not empty editRow}"><div class="warn-box mb-2">Updating salary details for <strong><c:out value="${editRow.StaffName}"/></strong>. Changes apply to payroll drafts generated from this date.</div></c:if>
          <form method="post" action="${ctx}/management/payroll/salary">
            <div class="form-group">
              <label for="salaryStaff">Staff member</label>
              <select id="salaryStaff" name="staffId" required>
                <option value="">Select staff</option>
                <c:forEach var="s" items="${staffSalary}">
                  <option value="${s.StaffID}" ${fStaff == s.StaffID ? 'selected' : ''}><c:out value="${s.StaffName}"/> - <c:out value="${s.Position}"/></option>
                </c:forEach>
              </select>
            </div>
            <div class="form-group"><label for="baseSalary">Base salary (RM per month)</label><input type="number" step="0.01" min="0" id="baseSalary" name="baseSalary" value="${fBase}" required></div>
            <div class="form-group"><label for="overtimeRate">Overtime rate (RM per hour)</label><input type="number" step="0.01" min="0" id="overtimeRate" name="overtimeRate" value="${fRate}" required></div>
            <div class="form-group"><label for="allowance">Monthly allowance (RM)</label><input type="number" step="0.01" min="0" id="allowance" name="allowance" value="${fAllow}" required></div>
            <div class="form-group"><label for="effectiveDate">Effective date</label><input type="date" id="effectiveDate" name="effectiveDate" value="${fDate}" required></div>
            <div class="form-actions">
              <button type="submit" class="btn">Save Salary Details</button>
              <c:if test="${not empty editRow}"><a class="btn btn-secondary" href="${ctx}/management/payroll/salary">Cancel</a></c:if>
            </div>
          </form>
          <div class="help mt-2">One salary profile per staff member. Saving again updates the same profile.</div>
        </div>

        <div class="card">
          <div class="card-pad" style="padding-bottom:0;"><div class="card-head"><div><h2 class="card-title">Staff salary profiles</h2><div class="card-sub">Payroll cannot be generated until every staff member has a profile</div></div></div></div>
          <div class="table-wrap">
            <table class="table">
              <thead><tr><th>Staff</th><th>Position</th><th>Base salary</th><th>Overtime rate</th><th>Allowance</th><th>Effective</th><th>Status</th><th>Action</th></tr></thead>
              <tbody>
              <c:forEach var="s" items="${staffSalary}">
                <tr>
                  <td class="strong"><c:out value="${s.StaffName}"/></td>
                  <td class="muted"><c:out value="${s.Position}"/></td>
                  <td><c:choose><c:when test="${s.HasSalary == 1}">RM <fmt:formatNumber value="${s.BaseSalary}" minFractionDigits="2" maxFractionDigits="2"/></c:when><c:otherwise>-</c:otherwise></c:choose></td>
                  <td><c:choose><c:when test="${s.HasSalary == 1}">RM <fmt:formatNumber value="${s.OvertimeRate}" minFractionDigits="2" maxFractionDigits="2"/></c:when><c:otherwise>-</c:otherwise></c:choose></td>
                  <td><c:choose><c:when test="${s.HasSalary == 1}">RM <fmt:formatNumber value="${s.Allowance}" minFractionDigits="2" maxFractionDigits="2"/></c:when><c:otherwise>-</c:otherwise></c:choose></td>
                  <td class="muted"><c:choose><c:when test="${s.HasSalary == 1}"><c:out value="${s.EffectiveDateText}"/></c:when><c:otherwise>-</c:otherwise></c:choose></td>
                  <td><span class="status status-${s.HasSalary == 1 ? 'available' : 'arrived'}">${s.HasSalary == 1 ? 'Complete' : 'Missing'}</span></td>
                  <td><a class="btn btn-sm btn-secondary" href="${ctx}/management/payroll/salary?edit=${s.StaffID}">${s.HasSalary == 1 ? 'Edit' : 'Add'}</a></td>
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
