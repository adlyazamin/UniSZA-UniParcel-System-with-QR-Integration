@echo off
setlocal
title UniParcel Prototype
pushd "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\run-prototype.ps1" %*
set RC=%ERRORLEVEL%
popd
if not "%RC%"=="0" (
  echo.
  echo Launcher stopped with exit code %RC%.
  pause
)
endlocal
