@echo off
REM Switch to Channel 0 (PC 1)
REM K850 keyboard and M720 mouse

cd /d "%~dp0"
REM Switch K850 keyboard (Slot 2)
hidapitester-windows-x86_64\hidapitester.exe --vidpid 046D:C52B --usage 0x0001 --usagePage 0xFF00 --open --send-output 0x10,0x02,0x08,0x11,0x00,0x00,0x00
REM Switch M720 mouse (Slot 1)
hidapitester-windows-x86_64\hidapitester.exe --vidpid 046D:C52B --usage 0x0001 --usagePage 0xFF00 --open --send-output 0x10,0x01,0x09,0x11,0x00,0x00,0x00
echo Switched to Channel 0
