@echo off
rem Replace / restore wind_input.exe + wind_tsf.dll (Excel codetable build, v56). Asks for admin rights.
rem The script lives in the sub folder; found by name so this file stays ASCII (no code page issues).
for /d %%D in ("%~dp0*") do if exist "%%D\install.ps1" (
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%%D\install.ps1" -Restore %*
    exit /b
)
echo install.ps1 not found. Please extract the whole zip first, then run this file again.
pause
