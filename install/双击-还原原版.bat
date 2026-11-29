@echo off
rem Replace / restore wind_input.exe (Excel codetable build). Asks for admin rights.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" -Restore %*
