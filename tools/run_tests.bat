@echo off
REM Runs the headless Godot test suite and writes the result to test_output.txt
setlocal
if "%GODOT%"=="" set GODOT=C:\Tools\godot\godot_console.exe
cd /d "%~dp0.."
echo === import === > test_output.txt
"%GODOT%" --headless --path . --import >> test_output.txt 2>&1
echo === tests === >> test_output.txt
"%GODOT%" --headless --path . res://tests/test_runner.tscn >> test_output.txt 2>&1
echo exit code %ERRORLEVEL% >> test_output.txt
endlocal
