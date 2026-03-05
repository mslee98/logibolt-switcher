@echo off
REM Switch to Channel 1 - PC 2 - Logi Bolt receiver
REM K950 keyboard and M850 mouse - Bolt pairing. Slots/params may need tuning - use debug_bolt_try.bat.

cd /d "%~dp0"
REM Logi Bolt receiver: VID 046D, PID C548. Unifying uses C52B.
REM Switch K950 keyboard - Slot 2, params 0x0a/0x1b - working combo from debug_bolt_try.
hidapitester-windows-x86_64\hidapitester.exe --vidpid 046D:C548 --usage 0x0001 --usagePage 0xFF00 --open --length 7 --send-output 0x10,0x02,0x0a,0x1b,0x01,0x00,0x00
REM Switch M850 mouse - Slot 1, params 0x0a/0x1b - working combo from debug_bolt_try_mouse.
hidapitester-windows-x86_64\hidapitester.exe --vidpid 046D:C548 --usage 0x0001 --usagePage 0xFF00 --open --length 7 --send-output 0x10,0x01,0x0a,0x1b,0x01,0x00,0x00
echo Switched to Channel 1 - Logi Bolt
