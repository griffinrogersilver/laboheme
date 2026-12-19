@echo off
REM Opens the project in the Godot editor.
if "%GODOT%"=="" set GODOT=C:\Tools\godot\godot.exe
cd /d "%~dp0.."
start "" "%GODOT%" --path . --editor
