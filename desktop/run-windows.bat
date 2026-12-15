@echo off
rem Run NetSim Lab from this folder without installing (needs Python 3.9+; uses an Edge app window if PySide6 isn't installed).
cd /d "%~dp0"
set PYTHONPATH=%~dp0
if exist "%LOCALAPPDATA%\NetSim Lab\venv\Scripts\pythonw.exe" (start "" "%LOCALAPPDATA%\NetSim Lab\venv\Scripts\pythonw.exe" -m netsim_desktop %*) else (py -3 -m netsim_desktop %*)
