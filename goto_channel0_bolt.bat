@echo off
REM Switch to Channel 0 - PC 1 - Logi Bolt receiver
REM Keyboard = Slot 4, Mouse = Slot 3 (found via debug_bolt_bruteforce_slots.bat [3])

cd /d "%~dp0"
set H=hidapitester-windows-x86_64\hidapitester.exe
set A=--vidpid 046D:C548 --usage 0x0001 --usagePage 0xFF00 --open --length 7

REM Keyboard Slot 4, then Mouse Slot 3
%H% %A% --send-output 0x10,0x04,0x0a,0x1b,0x00,0x00,0x00
%H% %A% --send-output 0x10,0x03,0x0a,0x1b,0x00,0x00,0x00
echo Switched to Channel 0 - Logi Bolt
