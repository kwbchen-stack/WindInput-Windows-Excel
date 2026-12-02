@echo off
rem Uninstall the Wangma classic look: switch back to factory look, remove buttons and theme.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0wangma-setup.ps1" -Uninstall %*
