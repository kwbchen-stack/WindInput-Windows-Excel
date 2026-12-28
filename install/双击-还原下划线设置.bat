@echo off
rem underline placeholder setting (v45)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0underline.ps1" -Undo
pause
