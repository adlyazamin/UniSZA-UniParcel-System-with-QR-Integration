<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="Scan QR Collection"/>
<c:set var="pageSubtitle" value="Verify and confirm parcel handover"/>
<c:set var="activeMenu" value="scan"/>
<!DOCTYPE html>
<html lang="en">
<%@ include file="/WEB-INF/views/includes/head.jspf" %>
<body>
<div class="app-shell">
  <%@ include file="/WEB-INF/views/includes/staff-sidebar.jspf" %>
  <div class="main">
    <%@ include file="/WEB-INF/views/includes/topbar.jspf" %>
    <div class="content">
      <%@ include file="/WEB-INF/views/includes/flash.jspf" %>
      <div class="grid grid-scanner">

        <div class="card card-pad">
          <h2 class="card-title">Scan QR code</h2>
          <p class="small muted">Ask the student to show their Collection QR, or enter the code manually.</p>
          <div class="scanner-view mt-2">
            <video id="cameraVideo" class="hidden" playsinline muted></video>
            <canvas id="cameraCanvas"></canvas>
            <div class="scanner-frame" id="scannerFrame">
              <c:choose>
                <c:when test="${not empty verification}">
                  <img src="${ctx}/qr-image?token=${verification.tx.QRCodeValue}" alt="Scanned collection QR">
                </c:when>
                <c:otherwise>
                  <div class="text-center muted"><div style="font-size:28px;font-weight:700;">QR</div><div class="tiny">Start camera or enter code</div></div>
                </c:otherwise>
              </c:choose>
            </div>
            <div class="scanner-hint" id="cameraStatus">Camera not started</div>
          </div>
          <div id="cameraError" class="small" style="color:var(--danger-text);margin-top:8px;"></div>
          <div class="form-actions mt-2">
            <button type="button" class="btn" id="startCameraBtn">Start Camera</button>
            <button type="button" class="btn btn-secondary hidden" id="stopCameraBtn">Stop Camera</button>
          </div>
          <div class="divider"></div>
          <form method="get" action="${ctx}/staff/scan">
            <div class="form-group">
              <label for="code">Enter collection code manually</label>
              <input type="text" id="code" name="code" value="<c:out value='${scannedCode}'/>" placeholder="Example: COL-20261227-0042" required>
            </div>
            <button type="submit" class="btn btn-secondary btn-block">Verify Code</button>
          </form>
          <div class="help mt-1">Demo active code: <strong>COL-20261227-0042</strong></div>
        </div>

        <div class="card card-pad">
          <div class="flex-between">
            <div><h2 class="card-title">Verification result</h2><div class="card-sub">Check the student and selected parcels</div></div>
            <c:if test="${not empty verification}">
              <span class="status status-${verification.tx.Status == 'ACTIVE' ? 'ready' : (verification.tx.Status == 'COMPLETED' ? 'collected' : 'expired')}">${verification.tx.Status == 'ACTIVE' ? 'QR valid' : verification.tx.Status}</span>
            </c:if>
          </div>

          <c:if test="${not empty scanError}">
            <div class="alert alert-error mt-2"><c:out value="${scanError}"/></div>
          </c:if>

          <c:choose>
            <c:when test="${empty verification}">
              <div class="empty-state" style="padding:70px 16px;">
                <div class="big">Scan a QR code</div>
                Use the camera or enter the collection code to see the student and parcel details here.
              </div>
            </c:when>
            <c:otherwise>
              <c:set var="canConfirm" value="${verification.tx.Status == 'ACTIVE'}"/>
              <c:forEach var="item" items="${verification.items}">
                <c:if test="${item.ParcelStatus != 'READY'}"><c:set var="canConfirm" value="${false}"/></c:if>
              </c:forEach>

              <div class="mt-2 small bold">Collection transaction</div>
              <div style="font-size:17px;font-weight:700;margin-top:2px;"><c:out value="${verification.tx.QRCodeValue}"/></div>
              <div class="tiny muted">Created <c:out value="${verification.tx.CreatedAtText}"/>
                <c:if test="${not empty verification.tx.CollectedAtText}"> &middot; Completed <c:out value="${verification.tx.CollectedAtText}"/></c:if>
              </div>

              <div class="verify-box mt-2">
                <span class="avatar" style="width:44px;height:44px;">${fn:substring(verification.tx.StudentName,0,1)}</span>
                <div class="grow">
                  <div class="bold"><c:out value="${verification.tx.StudentName}"/></div>
                  <div class="tiny muted"><c:out value="${verification.tx.StudentEmail}"/> &middot; <c:out value="${verification.tx.StudentRoom}"/></div>
                </div>
                <span class="status status-active">${verification.items.size()} parcel(s)</span>
              </div>

              <div class="mt-2 small bold">Selected parcels (${verification.items.size()})</div>
              <c:forEach var="item" items="${verification.items}">
                <div class="verify-parcel">
                  <span class="icon">PK</span>
                  <div class="grow">
                    <div class="bold"><c:out value="${item.TrackingNo}"/></div>
                    <div class="tiny muted"><c:out value="${item.Courier}"/> &middot; Stored at <c:out value="${item.LocationText}"/></div>
                  </div>
                  <span class="status status-${item.ParcelStatus == 'READY' ? 'ready' : (item.ParcelStatus == 'COLLECTED' ? 'collected' : 'arrived')}">${item.ParcelStatus == 'READY' ? 'Ready' : item.ParcelStatus}</span>
                </div>
              </c:forEach>

              <c:if test="${verification.tx.Status == 'COMPLETED'}">
                <div class="info-box mt-2">This QR code has already been used. Verified by <c:out value="${verification.tx.VerifiedByName}"/> on <c:out value="${verification.tx.CollectedAtText}"/>.</div>
              </c:if>
              <c:if test="${verification.tx.Status == 'EXPIRED'}">
                <div class="warn-box mt-2">This QR code has expired because the student generated a newer QR code. Ask the student to show the newest QR.</div>
              </c:if>
              <c:if test="${verification.tx.Status == 'ACTIVE' && !canConfirm}">
                <div class="warn-box mt-2">One or more selected parcels are no longer Ready. Collection cannot be confirmed. Ask the student to generate a new QR code.</div>
              </c:if>

              <form method="post" action="${ctx}/staff/scan" class="mt-2" onsubmit="return confirm('Confirm collection? This will mark the selected parcels as Collected.');">
                <input type="hidden" name="transactionId" value="${verification.tx.TransactionID}">
                <div class="checkbox-row" style="margin-bottom:12px;">
                  <input type="checkbox" id="confirmCheck" name="confirmCheck" value="yes" ${canConfirm ? '' : 'disabled'} required>
                  <label for="confirmCheck">I have checked the student ID and the parcels listed above.</label>
                </div>
                <div class="form-actions">
                  <a class="btn btn-secondary" href="${ctx}/staff/scan">Cancel</a>
                  <button type="submit" class="btn" ${canConfirm ? '' : 'disabled'}>Confirm Collection</button>
                </div>
              </form>
              <div class="tiny muted text-center mt-2">A collection receipt is stored in the transaction log.</div>
            </c:otherwise>
          </c:choose>
        </div>
      </div>
    </div>
  </div>
</div>
<script>window.UNIPARCEL_CONTEXT = "${ctx}";</script>
<script src="${ctx}/assets/js/jsQR.js"></script>
<script src="${ctx}/assets/js/app.js"></script>
</body>
</html>
