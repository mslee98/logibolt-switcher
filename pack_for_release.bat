@echo off
REM Pack only files needed to run - no venv, no source
cd /d "%~dp0"

set OUT=LOGI-KVM-BOLT-release
set ZIP=%OUT%.zip

if not exist dist\ChannelSwitcher.exe (
    echo dist\ChannelSwitcher.exe not found. Run build_exe.bat first.
    pause
    exit /b 1
)
if not exist hidapitester-windows-x86_64\hidapitester.exe (
    echo hidapitester-windows-x86_64\hidapitester.exe not found. Add that folder.
    pause
    exit /b 1
)

if exist "%OUT%" rd /s /q "%OUT%"
mkdir "%OUT%"

copy dist\ChannelSwitcher.exe "%OUT%\"
copy goto_channel0_bolt.bat "%OUT%\"
copy goto_channel1_bolt.bat "%OUT%\"
xcopy hidapitester-windows-x86_64 "%OUT%\hidapitester-windows-x86_64\" /e /i /q

(
echo ChannelSwitcher.exe - PC1/PC2 switch UI
echo goto_channel0_bolt.bat - channel 0
echo goto_channel1_bolt.bat - channel 1
echo.
echo Copy this folder to each PC. Run ChannelSwitcher.exe on the PC you are using.
) > "%OUT%\README.txt"

if exist "%ZIP%" del "%ZIP%"
powershell -NoProfile -Command "Compress-Archive -Path '%OUT%' -DestinationPath '%ZIP%'"

echo.
echo Done. Folder: %OUT%\
echo Zip: %ZIP%
echo Copy the zip to each PC, extract, then run ChannelSwitcher.exe
pause
