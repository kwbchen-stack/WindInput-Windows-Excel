@echo off
rem Replace / restore wind_input.exe + wind_tsf.dll (Excel codetable build, v26). Asks for admin rights.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" -Restore %*
