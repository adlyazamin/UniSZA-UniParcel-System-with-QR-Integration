@echo off
setlocal
title UniParcel Prototype - stop
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\stop-prototype.ps1" %*
echo.
pause
endlocal
