@echo off
cd /d "%~dp0"
if exist venv\Scripts\pythonw.exe (
    venv\Scripts\pythonw.exe channel_switcher_ui.py
) else (
    pythonw channel_switcher_ui.py
)
if errorlevel 1 (
    python channel_switcher_ui.py
    pause
)
