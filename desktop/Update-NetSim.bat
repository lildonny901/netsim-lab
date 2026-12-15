@echo off
rem Double-click to UPDATE an installed NetSim Lab from this folder. Your networks and settings are kept.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Update-NetSim.ps1" %*
pause
