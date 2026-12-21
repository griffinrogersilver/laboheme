@echo off
rem Double-click to switch the project to the saved day-206 version.
rem Add -Copy after the .ps1 name to get it in its own folder instead.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0return-to-day-206-gallery.ps1" %*
pause
