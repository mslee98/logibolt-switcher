@echo off
REM Try FF00/0002 (usage 0x0002) for keyboard - maybe keyboard uses 2nd interface. Run on PC 2.
cd /d "%~dp0"

set H=hidapitester-windows-x86_64\hidapitester.exe
set A1=--vidpid 046D:C548 --usage 0x0001 --usagePage 0xFF00 --open --length 7
set A2=--vidpid 046D:C548 --usage 0x0002 --usagePage 0xFF00 --open --length 7

echo Sending to FF00/0002 (2nd interface). Note which number switches KEYBOARD to PC 1.
echo.

echo [1] FF00/0002 - Slot 2, 0x0a,0x1b,0x00  (keyboard to ch0)
%H% %A2% --send-output 0x10,0x02,0x0a,0x1b,0x00,0x00,0x00
timeout /t 3 /nobreak >nul

echo [2] FF00/0002 - Slot 1, 0x0a,0x1b,0x00
%H% %A2% --send-output 0x10,0x01,0x0a,0x1b,0x00,0x00,0x00
timeout /t 3 /nobreak >nul

echo [3] FF00/0002 - Slot 3, 0x0a,0x1b,0x00
%H% %A2% --send-output 0x10,0x03,0x0a,0x1b,0x00,0x00,0x00
timeout /t 3 /nobreak >nul

echo [4] FF00/0002 then FF00/0001 - Slot2 on 0002, Slot3 on 0001 (keyboard then mouse)
%H% %A2% --send-output 0x10,0x02,0x0a,0x1b,0x00,0x00,0x00
%H% %A1% --send-output 0x10,0x03,0x0a,0x1b,0x00,0x00,0x00
timeout /t 3 /nobreak >nul

echo.
echo If [1] or [4] switched keyboard: we use FF00/0002 for keyboard. Tell which number worked.
pause
