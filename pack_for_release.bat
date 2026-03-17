@echo off
REM Release zip: goto_channel0_bolt.bat, goto_channel1_bolt.bat, hidapitester only
cd /d "%~dp0"

set OUT=LOGI-KVM-BOLT-release
set ZIP=%OUT%.zip

if not exist hidapitester-windows-x86_64\hidapitester.exe (
    echo hidapitester-windows-x86_64\hidapitester.exe not found. Add that folder.
    pause
    exit /b 1
)

if exist "%OUT%" rd /s /q "%OUT%"
mkdir "%OUT%"

copy goto_channel0_bolt.bat "%OUT%\"
copy goto_channel1_bolt.bat "%OUT%\"
copy debug_bolt_rediscover.bat "%OUT%\"
copy debug_bolt_rediscover_to2.bat "%OUT%\"
xcopy hidapitester-windows-x86_64 "%OUT%\hidapitester-windows-x86_64\" /e /i /q

if exist "%ZIP%" del "%ZIP%"
powershell -NoProfile -Command "Compress-Archive -Path '%OUT%' -DestinationPath '%ZIP%'"

echo.
echo Done. %ZIP% - 0/1 bat + rediscover + rediscover_to2 + hidapitester
pause
