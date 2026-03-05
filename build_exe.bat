@echo off
REM Build ChannelSwitcher.exe with PyInstaller
cd /d "%~dp0"

if exist venv\Scripts\activate.bat (
    call venv\Scripts\activate.bat
)

pip install pyinstaller -q
pip install keyboard pystray Pillow -q
if not exist icon.ico python create_icon.py

REM Close running exe so PyInstaller can overwrite dist\ChannelSwitcher.exe
taskkill /IM ChannelSwitcher.exe /F 2>nul
timeout /t 2 /nobreak >nul

pyinstaller --clean ChannelSwitcher.spec

echo.
echo Done. See dist\ChannelSwitcher.exe
echo Put exe in same folder as goto_channel0_bolt.bat and run.
pause
