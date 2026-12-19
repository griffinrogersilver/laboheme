@echo off
REM Launches the game.
if "%GODOT%"=="" set GODOT=C:\Tools\godot\godot.exe
cd /d "%~dp0.."
start "" "%GODOT%" --path .
