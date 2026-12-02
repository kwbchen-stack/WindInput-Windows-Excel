@echo off
rem Install the Wangma classic look for WindInput (theme + toolbar buttons). No admin needed.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0wangma-setup.ps1" %*
