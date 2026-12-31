(function () {
  'use strict';

  // Student parcel selection cards
  function initSelectCards() {
    var cards = document.querySelectorAll('.select-card');
    if (!cards.length) return;
    var countEl = document.getElementById('selectedCount');
    var btn = document.getElementById('generateQrBtn');
    var boxes = document.querySelectorAll('.select-card input[type=checkbox]');

    function refresh() {
      var checked = 0;
      document.querySelectorAll('.select-card').forEach(function (card) {
        var box = card.querySelector('input[type=checkbox]');
        if (box && box.checked) {
          card.classList.add('checked');
          checked++;
        } else {
          card.classList.remove('checked');
        }
      });
      if (countEl) countEl.textContent = checked + ' parcel' + (checked === 1 ? '' : 's') + ' selected';
      if (btn) btn.disabled = checked === 0;
    }

    cards.forEach(function (card) {
      card.addEventListener('click', function (e) {
        if (e.target.closest('a, button')) return;
        var box = card.querySelector('input[type=checkbox]');
        if (!box) return;
        if (e.target !== box) box.checked = !box.checked;
        refresh();
      });
    });
    boxes.forEach(function (box) { box.addEventListener('change', refresh); });
    refresh();
  }

  // Attendance status: clock fields are only needed for PRESENT / LATE
  function initAttendanceForm() {
    var status = document.getElementById('attendanceStatus');
    if (!status) return;
    var clockIn = document.getElementById('clockIn');
    var clockOut = document.getElementById('clockOut');
    function toggle() {
      var needTimes = status.value === 'PRESENT' || status.value === 'LATE';
      [clockIn, clockOut].forEach(function (el) {
        if (el) { el.disabled = !needTimes; el.required = needTimes; }
      });
    }
    status.addEventListener('change', toggle);
    toggle();
  }

  // User account form: show programme for STUDENT, position for STAFF / MANAGEMENT
  function initUserForm() {
    var role = document.getElementById('userRole');
    if (!role) return;
    var programme = document.getElementById('programmeGroup');
    var position = document.getElementById('positionGroup');
    function toggle() {
      var isStudent = role.value === 'STUDENT';
      if (programme) programme.classList.toggle('hidden', !isStudent);
      if (position) position.classList.toggle('hidden', isStudent);
    }
    role.addEventListener('change', toggle);
    toggle();
  }

  // Inventory edit button / form title
  function initInventoryForm() {
    var editId = document.getElementById('locationId');
    var title = document.getElementById('locationFormTitle');
    if (editId && title) {
      title.textContent = editId.value && editId.value !== '0' ? 'Edit storage location' : 'Add storage location';
    }
  }

  // Staff QR camera scanner using jsQR
  function initScanner() {
    var startBtn = document.getElementById('startCameraBtn');
    var stopBtn = document.getElementById('stopCameraBtn');
    var video = document.getElementById('cameraVideo');
    var canvas = document.getElementById('cameraCanvas');
    var frame = document.getElementById('scannerFrame');
    var status = document.getElementById('cameraStatus');
    var errEl = document.getElementById('cameraError');
    if (!startBtn || !video) return;
    var stream = null;
    var running = false;

    function setStatus(text) { if (status) status.textContent = text; }
    function stop() {
      running = false;
      if (stream) {
        stream.getTracks().forEach(function (t) { t.stop(); });
        stream = null;
      }
      if ('srcObject' in video) video.srcObject = null;
      video.classList.add('hidden');
      if (frame) frame.classList.remove('hidden');
      if (startBtn) startBtn.classList.remove('hidden');
      if (stopBtn) stopBtn.classList.add('hidden');
      setStatus('Camera not started');
    }

    function tick() {
      if (!running) return;
      if (video.readyState === video.HAVE_ENOUGH_DATA && window.jsQR) {
        canvas.width = video.videoWidth;
        canvas.height = video.videoHeight;
        var ctx = canvas.getContext('2d', { willReadFrequently: true });
        ctx.drawImage(video, 0, 0, canvas.width, canvas.height);
        var imageData = ctx.getImageData(0, 0, canvas.width, canvas.height);
        var code = window.jsQR(imageData.data, imageData.width, imageData.height, { inversionAttempts: 'dontInvert' });
        if (code && code.data) {
          var value = String(code.data).trim();
          running = false;
          if (stream) { stream.getTracks().forEach(function (t) { t.stop(); }); stream = null; }
          setStatus('QR detected: ' + value);
          window.location.href = window.UNIPARCEL_CONTEXT + '/staff/scan?code=' + encodeURIComponent(value);
          return;
        }
      }
      window.requestAnimationFrame(tick);
    }

    if (startBtn) {
      startBtn.addEventListener('click', function () {
        if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
          if (errEl) errEl.textContent = 'This browser cannot open the camera. Use manual code entry below.';
          return;
        }
        if (errEl) errEl.textContent = '';
        navigator.mediaDevices.getUserMedia({ video: { facingMode: 'environment' }, audio: false })
          .then(function (s) {
            stream = s;
            video.srcObject = s;
            video.classList.remove('hidden');
            if (frame) frame.classList.add('hidden');
            if (startBtn) startBtn.classList.add('hidden');
            if (stopBtn) stopBtn.classList.remove('hidden');
            setStatus('Camera ready - point at the student QR code');
            return video.play();
          })
          .then(function () { running = true; window.requestAnimationFrame(tick); })
          .catch(function (e) {
            if (errEl) errEl.textContent = 'Camera access failed: ' + (e && e.message ? e.message : 'permission denied') + '. Use manual code entry below.';
            stop();
          });
      });
    }
    if (stopBtn) stopBtn.addEventListener('click', stop);
    window.addEventListener('beforeunload', stop);
  }

  // Live character check for report dates / optional: no-op if fields absent
  document.addEventListener('DOMContentLoaded', function () {
    initSelectCards();
    initAttendanceForm();
    initUserForm();
    initInventoryForm();
    initScanner();
  });
})();
