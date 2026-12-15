@echo off
rem Double-click to install NetSim Lab (or update it if it's already installed).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install-NetSim.ps1" %*
pause
