@echo off
REM Opens the project in its own, isolated VS Code window.
cd /d "%~dp0.."
call "%LOCALAPPDATA%\Programs\Microsoft VS Code\bin\code.cmd" --new-window "%CD%"
