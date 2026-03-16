@echo off
REM After re-pairing or new keyboard/mouse: find which slot+params work now.
REM Run and note: which try made KEYBOARD switch, which made MOUSE switch.
cd /d "%~dp0"

set H=hidapitester-windows-x86_64\hidapitester.exe
set A=--vidpid 046D:C548 --usage 0x0001 --usagePage 0xFF00 --open --length 7

echo Re-discover keyboard and mouse - Channel 0. Note which line switches each device.
echo.

for %%s in (1 2 3) do (
  echo [Slot %%s] 0x08,0x11
  %H% %A% --send-output 0x10,0x0%%s,0x08,0x11,0x00,0x00,0x00
  timeout /t 2 /nobreak >nul
  echo [Slot %%s] 0x09,0x11
  %H% %A% --send-output 0x10,0x0%%s,0x09,0x11,0x00,0x00,0x00
  timeout /t 2 /nobreak >nul
  echo [Slot %%s] 0x09,0x1e
  %H% %A% --send-output 0x10,0x0%%s,0x09,0x1e,0x00,0x00,0x00
  timeout /t 2 /nobreak >nul
  echo [Slot %%s] 0x0a,0x1b
  %H% %A% --send-output 0x10,0x0%%s,0x0a,0x1b,0x00,0x00,0x00
  timeout /t 2 /nobreak >nul
)

echo.
echo Note: Keyboard switched at [Slot ?] ???  Mouse switched at [Slot ?] ???
echo Then update goto_channel0_bolt.bat and goto_channel1_bolt.bat with those slot and params.
pause
