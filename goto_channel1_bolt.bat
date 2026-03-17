@echo off
REM Switch to Channel 1 - PC 2 - Logi Bolt receiver
REM K950 keyboard and M850 mouse - Bolt pairing. Slots/params may need tuning - use debug_bolt_try.bat.

cd /d "%~dp0"
REM Logi Bolt receiver: VID 046D, PID C548. Unifying uses C52B.
REM 1 to 2 - Slot 1, 0x0a/0x1b from rediscover_to2 4th
hidapitester-windows-x86_64\hidapitester.exe --vidpid 046D:C548 --usage 0x0001 --usagePage 0xFF00 --open --length 7 --send-output 0x10,0x01,0x0a,0x1b,0x01,0x00,0x00
hidapitester-windows-x86_64\hidapitester.exe --vidpid 046D:C548 --usage 0x0001 --usagePage 0xFF00 --open --length 7 --send-output 0x10,0x01,0x0a,0x1b,0x01,0x00,0x00
echo Switched to Channel 1 - Logi Bolt
