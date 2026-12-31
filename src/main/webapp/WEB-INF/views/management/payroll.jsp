<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="Payroll Management"/>
<c:set var="pageSubtitle" value="Monthly salary and payroll records"/>
<c:set var="activeMenu" value="payroll"/>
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

      <div class="card card-pad mb-2">
        <div class="flex-between flex-wrap">
          <form method="get" action="${ctx}/management/payroll" class="search-row">
            <div class="form-group">
              <label for="payrollMonth">Payroll month</label>
              <input type="month" id="payrollMonth" name="month" value="${month}">
            </div>
            <button type="submit" class="btn">View Month</button>
          </form>
          <div class="flex flex-wrap">
            <span class="audience-badge">${monthLabel}</span>
            <c:if test="${summary.Finalised > 0}"><span class="status status-finalised">Finalised</span></c:if>
            <c:if test="${summary.Drafts > 0}"><span class="status status-draft">Draft</span></c:if>
            <c:if test="${summary.Records == 0}"><span class="status status-arrived">Not generated</span></c:if>
            <a class="btn btn-secondary btn-sm" href="${ctx}/management/payroll/salary">Manage Salary Details</a>
            <c:if test="${summary.Finalised == 0}">
              <form class="inline-form" method="post" action="${ctx}/management/payroll">
                <input type="hidden" name="action" value="generate">
                <input type="hidden" name="monthValue" value="${monthValue}">
                <input type="hidden" name="yearValue" value="${yearValue}">
                <button type="submit" class="btn btn-sm">Generate Payroll</button>
              </form>
            </c:if>
            <c:if test="${summary.Drafts > 0 && summary.Finalised == 0}">
              <form class="inline-form" method="post" action="${ctx}/management/payroll" onsubmit="return confirm('Finalise payroll? Finalised records cannot be edited.');">
                <input type="hidden" name="action" value="finalise">
                <input type="hidden" name="monthValue" value="${monthValue}">
                <input type="hidden" name="yearValue" value="${yearValue}">
                <button type="submit" class="btn btn-sm">Finalise Payroll</button>
              </form>
            </c:if>
          </div>
        </div>
      </div>

      <div class="grid grid-4 mb-2">
        <div class="stat-card"><div class="label">Gross pay</div><div class="value" style="font-size:21px;">RM <fmt:formatNumber value="${summary.GrossPay}" minFractionDigits="2" maxFractionDigits="2"/></div><div class="sub">Basic pay, overtime and allowances</div></div>
        <div class="stat-card"><div class="label">Overtime pay</div><div class="value" style="font-size:21px;">RM <fmt:formatNumber value="${summary.OvertimePay}" minFractionDigits="2" maxFractionDigits="2"/></div><div class="sub">Calculated from attendance overtime</div></div>
        <div class="stat-card"><div class="label">Deductions</div><div class="value" style="font-size:21px;">RM <fmt:formatNumber value="${summary.Deductions}" minFractionDigits="2" maxFractionDigits="2"/></div><div class="sub">Prototype rule: 5% of basic pay</div></div>
        <div class="stat-card"><div class="label">Net pay</div><div class="value accent" style="font-size:21px;">RM <fmt:formatNumber value="${summary.NetPay}" minFractionDigits="2" maxFractionDigits="2"/></div><div class="sub">${summary.Records} payroll record(s)</div></div>
      </div>

      <div class="card">
        <div class="card-pad" style="padding-bottom:0;">
          <div class="card-head"><div><h2 class="card-title">Payroll register - ${monthLabel}</h2><div class="card-sub">Review every row before finalising the payroll</div></div></div>
        </div>
        <div class="table-wrap">
          <table class="table">
            <thead><tr><th>Staff</th><th>Base salary</th><th>Overtime pay</th><th>Allowances</th><th>Deductions</th><th>Net pay</th><th>Status</th><th>Generated</th></tr></thead>
            <tbody>
            <c:choose>
              <c:when test="${empty payroll}">
                <tr><td colspan="8" class="empty-state">No payroll records for ${monthLabel}. Select Generate Payroll to create a draft for every active staff member.</td></tr>
              </c:when>
              <c:otherwise>
                <c:forEach var="p" items="${payroll}">
                  <tr>
                    <td class="strong"><c:out value="${p.StaffName}"/></td>
                    <td>RM <fmt:formatNumber value="${p.BasicPay}" minFractionDigits="2" maxFractionDigits="2"/></td>
                    <td>RM <fmt:formatNumber value="${p.OvertimePay}" minFractionDigits="2" maxFractionDigits="2"/></td>
                    <td>RM <fmt:formatNumber value="${p.Allowances}" minFractionDigits="2" maxFractionDigits="2"/></td>
                    <td>RM <fmt:formatNumber value="${p.Deductions}" minFractionDigits="2" maxFractionDigits="2"/></td>
                    <td class="strong">RM <fmt:formatNumber value="${p.NetPay}" minFractionDigits="2" maxFractionDigits="2"/></td>
                    <td><span class="status status-${p.Status == 'FINALISED' ? 'finalised' : 'draft'}">${p.Status}</span></td>
                    <td class="tiny muted"><c:out value="${p.GeneratedAtText}"/><br>${p.GeneratedBy}</td>
                  </tr>
                </c:forEach>
              </c:otherwise>
            </c:choose>
            </tbody>
          </table>
        </div>
      </div>

      <div class="info-box mt-2">
        <strong>Payroll rule</strong><br>
        Net pay = basic salary + overtime pay + allowances - deductions. Overtime pay = attendance overtime hours multiplied by the staff overtime rate. The 5% deduction is a prototype placeholder and must be confirmed with UniParcel management before FYP 2.
      </div>
    </div>
  </div>
</div>
<script src="${ctx}/assets/js/app.js"></script>
</body>
</html>
