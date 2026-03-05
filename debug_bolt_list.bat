@echo off
REM List Logi Bolt receiver and HID devices - for debugging
cd /d "%~dp0"

echo ========== Logi Bolt receiver - 046D:C548 - list-detail ==========
hidapitester-windows-x86_64\hidapitester.exe --vidpid 046D:C548 --list-detail
echo.

echo ========== Same receiver - list-usages ==========
hidapitester-windows-x86_64\hidapitester.exe --vidpid 046D:C548 --list-usages
echo.

echo ========== All HID devices with 046D - list ==========
hidapitester-windows-x86_64\hidapitester.exe --vidpid 046D:C548 --list
echo.
pause
